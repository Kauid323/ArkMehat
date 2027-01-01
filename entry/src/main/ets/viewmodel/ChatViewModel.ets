import { actionError } from './Actions';
import type { ChatMessage, ChatSearchItem, Conversation } from 'yhclient';
import { util } from '@kit.ArkTS';
import { ApiError, ApiErrorKind } from 'yhclient';
import { ChatSync } from '../sync/ChatSync';
import type { SessionScope, SentAttachment, UploadSource } from 'yhclient';
import { Delivery, MessageStore } from '../store/MessageStore';
import { MessageSender } from '../store/MessageSender';
import { MentionResolver } from '../store/Mentions';
import { stickerPacks } from '../store/Stickers';
import type { ChatAttachment, StickerPack } from '../store/Stickers';
import { AttachmentAction, selectAttachment, withAttachment } from '../storage/AttachmentPicker';
import type { common } from '@kit.AbilityKit';

@ObservedV2
export class ChatViewModel {
  readonly chat: Conversation;
  readonly store: MessageStore;
  readonly mentions: MentionResolver;
  readonly sync: ChatSync;
  @Trace preparing: boolean = false;
  @Trace attachmentError: string = '';
  @Trace loading: boolean = false;
  @Trace error: string = '';
  @Trace selfId: string = '';
  private readonly session: SessionScope;
  private readonly sender: MessageSender;
  private readonly onExpired: () => void;

  constructor(session: SessionScope, sync: ChatSync, onExpired: () => void) {
    this.session = session;
    this.selfId = session.accountId;
    this.sync = sync;
    this.chat = sync.chat;
    this.store = sync.store;
    this.mentions = new MentionResolver(session);
    this.sender = new MessageSender(session, this.chat, this.store);
    this.onExpired = onExpired;
  }

  @Trace working: boolean = false;
  @Trace actionMessage: string = '';
  @Trace matches: ChatSearchItem[] = [];
  @Trace contextRows: ChatMessage[] = [];
  @Trace targets: Conversation[] = [];
  private focusMsgId: string = '';
  private positionVersion: number = 0;
  @Trace focusTick: number = 0;

  takeFocus(): string {
    const id = this.focusMsgId;
    this.focusMsgId = '';
    return id;
  }

  clearPosition(): void {
    this.positionVersion++;
    this.contextRows = [];
  }

  requestFocus(msgId: string): void {
    if (!msgId) {
      return;
    }
    this.focusMsgId = msgId;
    this.focusTick++;
  }

  async locate(msgId: string): Promise<ChatMessage | undefined> {
    if (!this.session.isActive()) {
      return undefined;
    }
    try {
      const version = this.positionVersion;
      return await this.sync.locate(msgId, () => version === this.positionVersion);
    } catch (error) {
      if (error instanceof ApiError && error.kind === ApiErrorKind.Auth) {
        this.onExpired();
      }
      return undefined;
    }
  }

  async perform(action: string, text: string = '', row?: ChatMessage, target?: Conversation): Promise<boolean> {
    if (this.working || !this.session.isActive()) {
      return false;
    }
    this.working = true;
    this.actionMessage = '';
    const api = this.session.api;
    const chatId = this.chat.chatId;
    const chatType = this.chat.chatType;
    try {
      if (action === 'search') {
        this.contextRows = [];
        this.matches = await api.search.chat.execute({ word: text.trim(), chatId: chatId, chatType: chatType,
          type: 'all', size: 30, time: 9999999999999, direction: 1 });
        if (!this.matches.length) {
          this.actionMessage = '未找到相关消息';
        }
      } else if (action === 'locate') {
        const version = this.positionVersion;
        const result = await api.msg.listMessageByMidSeq.execute({ chatId: chatId, chatType: chatType,
          msgId: text, size: 21, beforeSize: 10, afterSize: 10 });
        if (version !== this.positionVersion) {
          return false;
        }
        this.contextRows = result.messages;
        if (!this.contextRows.length) {
          this.actionMessage = '消息已不可用';
        }
      } else if (action === 'targets') {
        this.targets = (await api.conversation.list.execute({ page: 1, size: 50 })).conversations;
        if (!this.targets.length) {
          this.actionMessage = '没有可转发的会话';
        }
      } else if (row && !row.recalled && row.msgId) {
        if (action === 'forward' && target) {
          await api.msg.msgForward.execute({ msgId: row.msgId, chatType: chatType,
            receive: [{ chatId: target.chatId, chatType: target.chatType }] });
        } else if (action === 'recall' || action === 'edit') {
          if (action === 'recall') {
            await api.msg.recallMsg.execute({ msgIds: [row.msgId], chatId: chatId, chatType: chatType });
          } else {
            await api.msg.editMessage.execute({ msgId: row.msgId, chatId: chatId, chatType: chatType,
              parentId: row.parentId, text: text, content: row.quote ? { parent: row.quote } : undefined });
          }
          this.store.patchText(row.msgId, text, action === 'recall');
          this.sync.sent();
        }
      } else {
        this.actionMessage = '消息已不可用';
        return false;
      }
      return this.session.isActive();
    } catch (error) {
      this.actionMessage = actionError(this.session, error as Error, this.onExpired);
      return false;
    } finally {
      this.working = false;
    }
  }

  async load(earlier: boolean): Promise<boolean> {
    if (!this.session.isActive() || this.preparing || this.loading || this.store.delivery === Delivery.Sending ||
      (earlier && !this.store.hasEarlier)) {
      return false;
    }
    this.loading = true;
    this.error = '';
    try {
      if (earlier) {
        await this.sync.earlier();
      } else {
        await this.sync.pull();
      }
      if (!this.session.isActive()) {
        return false;
      }
      // Some email logins only supply an address, which is not a sender ID.
      if (!earlier && this.selfId.includes('@')) {
        this.resolveSelf();
      }
      return true;
    } catch (error) {
      if (this.session.isActive()) {
        if (error instanceof ApiError && error.kind === ApiErrorKind.Auth) {
          this.onExpired();
        } else {
          this.error = error instanceof ApiError ? error.message : '加载消息失败';
        }
      }
      return false;
    } finally {
      this.loading = false;
    }
  }

  private async resolveSelf(): Promise<void> {
    try {
      const me = await this.session.api.user.info.execute();
      if (this.session.isActive()) {
        this.selfId = me.userId;
      }
    } catch (error) {
      if (this.session.isActive() && error instanceof ApiError && error.kind === ApiErrorKind.Auth) {
        this.onExpired();
      }
    }
  }

  @Trace packs: StickerPack[] = [];
  @Trace stickerTab: number = 0;
  @Trace showStickerNames: boolean = true;
  @Trace loadingPacks: boolean = false;
  @Trace packError: string = '';

  @Computed
  get canSendSticker(): boolean {
    return !this.loading && !this.preparing && !this.store.sendError && !this.store.outgoingAttachment &&
      this.store.delivery !== Delivery.Sending;
  }

  async loadStickers(refresh: boolean = false): Promise<void> {
    if (!this.session.isActive() || this.loadingPacks || (!refresh && this.packs.length)) {
      return;
    }
    this.loadingPacks = true;
    this.packError = '';
    try {
      const result = await this.session.api.sticker.list.execute();
      if (this.session.isActive()) {
        const selected = this.packs[this.stickerTab]?.id;
        const packs = stickerPacks(result);
        this.stickerTab = Math.max(0, packs.findIndex(pack => pack.id === selected));
        this.packs = packs;
      }
    } catch (error) {
      this.packError = actionError(this.session, error as Error, this.onExpired);
      if (this.packs.length && this.packError) {
        this.attachmentError = this.packError;
      }
    } finally {
      this.loadingPacks = false;
    }
  }

  async send(attachment?: ChatAttachment): Promise<boolean> {
    if (!this.session.isActive() || this.loading || this.preparing || this.store.delivery === Delivery.Sending ||
      (!attachment && (!this.store.draft.trim() || this.store.outgoingAttachment))) {
      return false;
    }
    try {
      this.attachmentError = '';
      await this.sender.send(this.selfId, attachment);
    } catch (error) {
      if (this.session.isActive() && error instanceof ApiError && error.kind === ApiErrorKind.Auth) {
        this.onExpired();
      }
      return false;
    }
    if (!this.session.isActive() || this.store.delivery !== Delivery.Sent) {
      return false;
    }
    this.sync.sent();
    return true;
  }

  async sendAttachment(context: common.UIAbilityContext, action: AttachmentAction): Promise<boolean> {
    if (!this.session.isActive() || this.loading || this.preparing || this.store.outgoingAttachment ||
      this.store.delivery === Delivery.Sending) {
      return false;
    }
    this.preparing = true;
    this.attachmentError = '';
    let uploaded: SentAttachment | undefined = undefined;
    try {
      const selection = await selectAttachment(context, action);
      if (!selection || !this.session.isActive()) {
        return false;
      }
      const pending = this.store.beginMedia(this.selfId, util.generateRandomUUID().replace(/-/g, ''),
        selection.uri, selection.type, selection.name);
      await withAttachment(selection, context.cacheDir, async (source: UploadSource): Promise<void> => {
        if (this.session.isActive()) {
          if (source.width && source.height) {
            pending.aspect = Math.max(0.45, Math.min(2.6, source.width / source.height));
          }
          uploaded = await this.session.api.media.upload.execute(source, (percent: number) => {
            if (percent > pending.percent) {
              pending.percent = percent;
            }
          });
          pending.percent = 100;
        }
      });
    } catch (error) {
      if (this.session.isActive()) {
        if (error instanceof ApiError && error.kind === ApiErrorKind.Auth) {
          this.onExpired();
        } else {
          this.attachmentError = error instanceof ApiError ? error.message : '无法读取附件，请重新选择';
        }
      }
      return false;
    } finally {
      if (!uploaded) {
        this.store.removePending();
      }
      this.preparing = false;
    }
    return uploaded ? this.send(uploaded) : false;
  }
}
