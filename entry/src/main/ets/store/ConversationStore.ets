import { ApiError, ApiErrorKind } from 'yhclient';
import type { Conversation, SessionScope } from 'yhclient';

export function chatKey(chat: Conversation): string {
  return `${chat.chatType}:${chat.chatId}`;
}

@ObservedV2
export class ConversationStore {
  @Trace items: Conversation[] = [];
  @Trace loading: boolean = false;
  @Trace message: string = '';
  @Trace reconnecting: boolean = false;
  private readonly session: SessionScope;
  private readonly expired: () => void;
  private readonly readPending: Set<string> = new Set();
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

  async read(chat: Conversation): Promise<void> {
    const key = chatKey(chat);
    if (!this.session.isActive() || this.readPending.has(key)) {
      return;
    }
    this.readPending.add(key);
    try {
      await this.session.api.conversation.dismissNotification.execute({ chatId: chat.chatId });
      if (this.session.isActive()) {
        this.revision++;
        this.invalidate(chat.chatId);
      }
    } catch (error) {
      if (this.session.isActive() && error instanceof ApiError && error.kind === ApiErrorKind.Auth) {
        this.expired();
      }
    } finally {
      this.readPending.delete(key);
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
          this.items = items;
          this.complete = true;
          break;
        }
        if (!full && wanted.size === 0) {
          // Preserve the untouched tail, including its scroll anchor, during a live update.
          this.items = items.concat(this.items.filter(item => !seen.has(chatKey(item))));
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
