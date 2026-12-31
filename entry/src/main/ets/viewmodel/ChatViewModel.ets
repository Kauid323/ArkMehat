import { ApiError, ApiErrorKind } from 'yhclient';
import { ChatSync } from '../sync/ChatSync';
import type { Conversation, SessionScope } from 'yhclient';
import { Delivery, MessageStore } from '../store/MessageStore';
import { MessageSender } from '../store/MessageSender';

@ObservedV2
export class ChatViewModel {
  readonly chat: Conversation;
  readonly store: MessageStore;
  readonly sync: ChatSync;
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
    this.sender = new MessageSender(session, this.chat, this.store);
    this.onExpired = onExpired;
  }

  async load(earlier: boolean): Promise<boolean> {
    if (!this.session.isActive() || this.loading || this.store.delivery === Delivery.Sending ||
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
      if (this.selfId.includes('@') && this.store.items.some(item => !item.position && !!item.senderId)) {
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
    this.sync.sent();
    return this.load(false);
  }
}
