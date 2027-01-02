import { ApiError, ApiErrorKind } from 'yhclient';
import type { ChatMessage, Conversation, LiveEvent, SessionScope } from 'yhclient';
import { MessageStore, compareMessages } from '../store/MessageStore';
import { ConversationStore } from '../store/ConversationStore';

export const HISTORY_PAGE_SIZE: number = 30;

// One confirmed history cursor per chat. A socket push alone never advances it.
export class ChatSync {
  readonly chat: Conversation;
  readonly store: MessageStore = new MessageStore();
  private readonly session: SessionScope;
  private readonly conversations: ConversationStore;
  private readonly expired: () => void;
  private cursor?: ChatMessage;
  private timer: number = -1;
  private running: boolean = false;
  private streamPending: boolean = false;
  private pending: boolean = false;
  private changes: Set<string> = new Set();
  private readonly arrivedDuringPull: Set<string> = new Set();
  private reading: boolean = false;
  private pendingRead: string = '';
  private lastRead: string = '';
  private retries: number = 0;

  constructor(session: SessionScope, chat: Conversation, conversations: ConversationStore, expired: () => void) {
    this.session = session;
    this.chat = chat;
    this.conversations = conversations;
    this.expired = expired;
  }

  dispose(): void {
    clearTimeout(this.timer);
    this.store.onLive = undefined;
    this.store.onLocalSend = undefined;
  }

  async markRead(): Promise<void> {
    const items = this.store.items;
    const last = items[items.length - 1]?.msgId === this.store.pendingMessage?.row.msgId ? items[items.length - 2] : items[items.length - 1];
    if (!last || !last.msgId || last.msgId === this.lastRead || !this.session.isActive()) {
      return;
    }
    if (this.reading) {
      this.pendingRead = last.msgId;
      return;
    }
    this.reading = true;
    if (await this.conversations.read(this.chat)) {
      this.lastRead = last.msgId;
    }
    this.reading = false;
    const pending = this.pendingRead;
    this.pendingRead = '';
    if (pending && pending !== last.msgId && pending === this.store.items[this.store.items.length - 1]?.msgId) {
      this.markRead();
    }
  }

  sent(): void {
    this.conversations.invalidate(this.chat.chatId);
    // Let the acknowledged row enter first. Reconcile metadata through the normal live queue.
    this.schedule();
  }

  receive(event: LiveEvent): void {
    if (this.running && event.msgId && this.store.find(event.msgId)) {
      this.arrivedDuringPull.add(event.msgId);
    }
    if (event.command === 'stream_message') {
      this.streamPending = true;
      this.store.appendStream(event.msgId, event.delta);
      // A stream starts with push_message. Do not refetch on every token.
      this.schedule(1200, true);
      return;
    }
    if (event.message && (event.msgId || event.message.sequence)) {
      this.store.push(event.message, event.command);
      if (event.msgId && (event.command === 'edit_message' || event.message.recalled)) {
        this.changes.add(event.msgId);
      }
    }
    this.schedule();
  }

  schedule(delay: number = 400, debounce: boolean = false): void {
    if (!this.session.isActive() || (this.timer >= 0 && !debounce)) {
      return;
    }
    clearTimeout(this.timer);
    this.timer = setTimeout(() => {
      this.timer = -1;
      if (this.streamPending) {
        this.streamPending = false;
        this.conversations.invalidate(this.chat.chatId);
      }
      this.reconcile();
    }, delay);
  }

  private async reconcile(): Promise<void> {
    try {
      await this.pull(true);
      this.retries = 0;
    } catch (error) {
      if (!this.session.isActive()) {
        return;
      }
      if (error instanceof ApiError && error.kind === ApiErrorKind.Auth) {
        this.expired();
      } else if (++this.retries <= 3) {
        this.schedule(1500 * this.retries);
      }
    }
  }

  private async page(before: string): Promise<ChatMessage[]> {
    const result = await this.session.api.msg.listMessage.execute({
      chatId: this.chat.chatId, chatType: this.chat.chatType, size: HISTORY_PAGE_SIZE, previousMsgId: before
    });
    return result.messages.sort(compareMessages);
  }

  async earlier(): Promise<void> {
    const cursor = this.store.cursor();
    if (cursor) {
      const messages = await this.page(cursor);
      if (this.session.isActive()) {
        this.store.merge(messages, true);
      }
    }
  }

  // Walk back through contiguous history pages until the target message is in the store.
  async locate(msgId: string, current: () => boolean, maxPages: number = 10): Promise<ChatMessage | undefined> {
    if (!msgId || !this.session.isActive()) {
      return undefined;
    }
    const existing = this.store.find(msgId);
    if (existing) {
      return existing;
    }
    const visited = new Set<string>();
    for (let i = 0; i < maxPages; i++) {
      if (!this.session.isActive()) {
        return undefined;
      }
      const cursor = this.store.cursor();
      if (!cursor || visited.has(cursor)) {
        break;
      }
      visited.add(cursor);
      const messages = await this.page(cursor);
      if (!current() || !this.session.isActive() || !messages.length) {
        break;
      }
      this.store.merge(messages, true);
      const hit = this.store.find(msgId);
      if (hit) {
        return hit;
      }
      if (this.store.items[0]?.msgId === cursor) {
        break;
      }
    }
    return undefined;
  }

  async pull(live: boolean = false): Promise<void> {
    if (this.running) {
      this.pending = true;
      return;
    }
    this.running = true;
    this.arrivedDuringPull.clear();
    try {
      const anchor = this.cursor;
      const visited = new Set<string>();
      const batch: ChatMessage[] = [];
      let before = '';
      let newest: ChatMessage | undefined = undefined;
      // list-message-by-seq can jump back to the latest 30. Walk backwards by ID
      // until reaching the last committed sequence, even after a long disconnect.
      while (this.session.isActive()) {
        const page = await this.page(before);
        if (!this.session.isActive() || !page.length) {
          break;
        }
        newest = newest ?? page[page.length - 1];
        batch.push(...page);
        if (!anchor || page.some(row => !!row.msgId && row.msgId === anchor.msgId) ||
          compareMessages(page[0], anchor) <= 0) {
          break;
        }
        before = page[0].msgId;
        if (!before || visited.has(before)) {
          throw new Error('历史消息分页没有前进');
        }
        visited.add(before);
      }
      if (!this.session.isActive()) {
        return;
      }
      // An edit may refer to an older row outside the latest window.
      for (const id of Array.from(this.changes)) {
        if (this.store.find(id) && !batch.some(row => row.msgId === id)) {
          const match = await this.session.api.msg.listMessageByMidSeq.execute({
            chatId: this.chat.chatId, chatType: this.chat.chatType, msgId: id
          });
          if (!this.session.isActive()) {
            return;
          }
          const row = match.messages.find(item => item.msgId === id);
          if (row) {
            batch.push(row);
          }
        }
        if (!this.arrivedDuringPull.has(id)) {
          this.changes.delete(id);
        }
      }
      if (batch.length) {
        // Reconnect fetches newest pages first. Insert the catch-up batch in
        // chronological order so it extends the tail instead of shifting it.
        if (visited.size) {
          batch.sort(compareMessages);
        }
        // Do not overwrite a delta or partial edit that arrived after this HTTP snapshot.
        this.store.merge(batch.filter(row => row.recalled || !this.arrivedDuringPull.has(row.msgId)), false, live);
        if (newest && (!anchor || compareMessages(newest, anchor) > 0)) {
          this.cursor = newest;
        }
      }
    } finally {
      this.arrivedDuringPull.clear();
      this.running = false;
      if (this.pending) {
        this.pending = false;
        this.schedule(0);
      }
    }
  }
}
