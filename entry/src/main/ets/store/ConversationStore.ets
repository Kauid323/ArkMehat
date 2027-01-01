import { ApiError, ApiErrorKind } from 'yhclient';
import type { Conversation, SessionScope } from 'yhclient';
import { notifications } from '../notification/NotificationService';

export function chatKey(chat: Conversation): string {
  return `${chat.chatType}:${chat.chatId}`;
}

@ObservedV2
export class ConversationStore {
  @Trace items: Conversation[] = [];
  @Trace loading: boolean = false;
  @Trace message: string = '';
  @Trace reconnecting: boolean = false;
  onRefresh?: (apply: () => void) => void;
  @Trace pinned: string[] = [];
  @Trace changing: boolean = false;
  private pinVersion: number = 0;
  private readonly session: SessionScope;
  private readonly expired: () => void;
  private readonly dirty: Set<string> = new Set();
  private full: boolean = false;
  private complete: boolean = false;
  private timer: number = -1;
  private revision: number = 0;

  constructor(session: SessionScope, expired: () => void) {
    this.session = session;
    this.expired = expired;
  }

  dispose(): void {
    clearTimeout(this.timer);
    this.onRefresh = undefined;
    this.dirty.clear();
  }

  // Batch bursts. Re-read server order, unread counts and mentions, not +1 per frame.
  invalidate(chatId: string = ''): void {
    if (!this.session.isActive()) {
      return;
    }
    if (!chatId) {
      this.full = true;
    } else {
      this.dirty.add(chatId);
    }
    if (this.timer < 0 && !this.loading) {
      this.timer = setTimeout(() => { this.refresh(false); }, 350);
    }
  }

  async read(chat: Conversation): Promise<boolean> {
    if (!this.session.isActive()) {
      return false;
    }
    try {
      await this.session.api.conversation.dismissNotification.execute({ chatId: chat.chatId });
      if (this.session.isActive()) {
        notifications.cancelConversation(chat.chatType, chat.chatId);
        this.revision++;
        this.invalidate(chat.chatId);
        return true;
      }
    } catch (error) {
      if (this.session.isActive() && error instanceof ApiError && error.kind === ApiErrorKind.Auth) {
        this.expired();
      }
    }
    return false;
  }

  private rearrange(apply: () => void): void {
    if (this.onRefresh) {
      this.onRefresh(apply);
    } else {
      apply();
    }
  }

  async loadPins(): Promise<void> {
    const version = ++this.pinVersion;
    try {
      const data = await this.session.api.sticky.list.execute();
      if (this.session.isActive() && version === this.pinVersion) {
        this.rearrange(() => {
          this.pinned = (data.sticky ?? []).filter(item => !item.delFlag).map(item => item.chatType + ':' + item.chatId);
        });
      }
    } catch (error) {
      if (this.session.isActive() && error instanceof ApiError && error.kind === ApiErrorKind.Auth) {
        this.expired();
      }
    }
  }

  async change(chat: Conversation, action: string): Promise<void> {
    if (this.changing || !this.session.isActive()) {
      return;
    }
    this.changing = true;
    const key = chatKey(chat);
    const api = this.session.api;
    try {
      if (action === 'pin') {
        const remove = this.pinned.includes(key);
        const endpoint = remove ? api.sticky.delete : api.sticky.add;
        await endpoint.execute({ chatId: chat.chatId, chatType: chat.chatType });
        this.pinVersion++;
        this.rearrange(() => {
          this.pinned = remove ? this.pinned.filter(id => id !== key) : [key].concat(this.pinned);
        });
      } else if (action === 'mute') {
        await api.friend.noNotify.execute({ chatId: chat.chatId, noNotify: chat.noNotify ? 0 : 1 });
      } else if (action === 'remove') {
        await api.conversation.remove.execute({ chatId: chat.chatId });
        notifications.cancelConversation(chat.chatType, chat.chatId);
        this.rearrange(() => {
          this.items = this.items.filter(item => chatKey(item) !== key);
        });
      } else {
        await api.conversation.dismissNotification.execute({ chatId: chat.chatId });
        notifications.cancelConversation(chat.chatType, chat.chatId);
      }
      this.revision++;
      this.invalidate();
    } catch (error) {
      if (error instanceof ApiError && error.kind === ApiErrorKind.Auth) {
        this.expired();
      } else {
        this.message = error instanceof ApiError ? error.message : '操作失败，请重试';
      }
    } finally {
      this.changing = false;
    }
  }

  private publish(items: Conversation[], initial: boolean): void {
    // Initial pages populate incrementally. Only animate a refresh of an existing list.
    if (!initial && this.onRefresh) {
      this.onRefresh(() => { this.items = items; });
    } else {
      this.items = items;
    }
  }

  async refresh(all: boolean = true): Promise<void> {
    if (!this.session.isActive()) {
      return;
    }
    if (this.loading) {
      this.full = this.full || all;
      return;
    }
    clearTimeout(this.timer);
    this.timer = -1;
    const full = all || this.full || !this.complete;
    const wanted = new Set(this.dirty);
    this.dirty.clear();
    this.full = false;
    const revision = this.revision;
    this.loading = true;
    const items: Conversation[] = [];
    const seen = new Set<string>();
    const initial = this.items.length === 0;
    try {
      for (let page = 1; this.session.isActive(); page++) {
        const result = await this.session.api.conversation.list.execute({ page: page, size: 30 });
        if (!this.session.isActive() || revision !== this.revision) {
          this.full = this.full || full;
          return;
        }
        const before = items.length;
        for (const item of result.conversations) {
          const key = chatKey(item);
          if (!seen.has(key)) {
            seen.add(key);
            wanted.delete(item.chatId);
            items.push(item);
          }
        }
        const end = items.length === before || (result.total > 0 ? items.length >= result.total :
          result.conversations.length < 30);
        if (end) {
          this.publish(items, initial);
          this.complete = true;
          break;
        }
        if (!full && wanted.size === 0) {
          // Preserve the untouched tail, including its scroll anchor, during a live update.
          this.publish(items.concat(this.items.filter(item => !seen.has(chatKey(item)))), initial);
          break;
        }
        if (initial) {
          this.items = items.slice();
        }
      }
      this.message = '';
    } catch (error) {
      if (this.session.isActive()) {
        if (error instanceof ApiError && error.kind === ApiErrorKind.Auth) {
          this.expired();
        } else {
          this.message = error instanceof ApiError ? error.message : '加载会话失败，请重试';
        }
      }
    } finally {
      this.loading = false;
      if (this.session.isActive() && (this.full || this.dirty.size)) {
        this.timer = setTimeout(() => { this.refresh(false); }, 350);
      }
    }
  }
}
