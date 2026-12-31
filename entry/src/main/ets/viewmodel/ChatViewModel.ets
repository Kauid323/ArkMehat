import { ApiError, ApiErrorKind } from 'yhclient';
import type { Conversation, SessionScope } from 'yhclient';
import { Delivery, MessageStore } from '../store/MessageStore';
import { MessageSender } from '../store/MessageSender';

@ObservedV2
export class ChatViewModel {
  readonly chat: Conversation;
  readonly store: MessageStore = new MessageStore();
  @Trace loading: boolean = false;
  @Trace error: string = '';
  @Trace selfId: string = '';
  private readonly session: SessionScope;
  private readonly sender: MessageSender;
  private readonly onExpired: () => void;
  private readonly onSent: (text: string) => void;

  constructor(session: SessionScope, chat: Conversation, onExpired: () => void, onSent: (text: string) => void) {
    this.session = session;
    this.selfId = session.accountId;
    this.chat = chat;
    this.sender = new MessageSender(session, chat, this.store);
    this.onExpired = onExpired;
    this.onSent = onSent;
  }

  async load(earlier: boolean): Promise<boolean> {
    if (!this.session.isActive() || this.loading || this.store.delivery === Delivery.Sending ||
      (earlier && !this.store.hasEarlier)) {
      return false;
    }
    this.loading = true;
    this.error = '';
    try {
      const result = await this.session.api.msg.listMessage.execute({
        chatId: this.chat.chatId, chatType: this.chat.chatType, size: 30,
        previousMsgId: earlier ? this.store.cursor() : ''
      });
      if (!this.session.isActive()) {
        return false;
      }
      this.store.merge(result.messages, earlier);
      // Some email logins only supply an address, which is not a sender ID.
      if (this.selfId.includes('@') && result.messages.some(item => !item.position)) {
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

  async send(): Promise<boolean> {
    if (!this.session.isActive() || this.loading || !this.store.draft.trim() || this.store.delivery === Delivery.Sending) {
      return false;
    }
    const text = this.store.draft;
    try {
      await this.sender.send();
    } catch (error) {
      if (this.session.isActive() && error instanceof ApiError && error.kind === ApiErrorKind.Auth) {
        this.onExpired();
      }
      return false;
    }
    if (!this.session.isActive() || this.store.delivery !== Delivery.Sent) {
      return false;
    }
    this.onSent(text);
    return this.load(false);
  }
}
