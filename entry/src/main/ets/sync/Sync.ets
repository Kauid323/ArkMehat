import type { ChatMessage, Conversation, LiveEvent, LiveListener, SessionScope } from 'yhclient';
import { chatKey, ConversationStore } from '../store/ConversationStore';
import { notifications } from '../notification/NotificationService';
import { ChatSync } from './ChatSync';

export class Sync implements LiveListener {
  readonly conversations: ConversationStore;
  private readonly chats: Map<string, ChatSync> = new Map();
  private readonly session: SessionScope;
  private readonly generation: number;
  private readonly onExpired: () => void;
  private userId: string = '';
  private stopped: boolean = false;

  constructor(session: SessionScope, onExpired: () => void) {
    this.session = session;
    this.generation = session.generation();
    this.onExpired = onExpired;
    this.conversations = new ConversationStore(session, onExpired);
  }

  private active(): boolean {
    return !this.stopped && this.session.isActive() && this.session.generation() === this.generation;
  }

  open(chat: Conversation): ChatSync {
    const key = chatKey(chat);
    const cached = this.chats.get(key);
    if (cached) {
      return cached;
    }
    const state = new ChatSync(this.session, chat, this.conversations, this.onExpired);
    this.chats.set(key, state);
    return state;
  }

  replySent(chat: Conversation, sent?: ChatMessage): void {
    if (sent) {
      this.chats.get(chatKey(chat))?.store.push(sent, 'push_message');
    }
    this.conversations.invalidate(chat.chatId);
  }

  connected(userId: string): void {
    if (!this.active()) {
      return;
    }
    this.userId = userId;
    this.conversations.reconnecting = false;
    this.conversations.invalidate();
    let delay = 0;
    this.chats.forEach(chat => {
      chat.schedule(delay);
      delay += 150;
    });
  }

  disconnected(): void {
    if (this.active()) {
      this.conversations.reconnecting = true;
    }
  }

  expired(): void {
    if (this.active()) {
      this.onExpired();
    }
  }

  receive(event: LiveEvent): void {
    if (!this.active()) {
      return;
    }
    const sender = event.message?.senderId ?? '';
    let id = event.chatId;
    let type = event.chatType;
    // Incoming private pushes can address this account in BOTH chat_id and recv_id.
    // Self echoes from another device use the peer chat_id, or recv_id as fallback.
    if (sender && sender !== this.userId && (type === 1 || (!!id && id === event.recvId && type !== 2))) {
      id = sender;
      type = event.message?.senderType === 3 ? 3 : 1;
    } else if (sender === this.userId && type === 1 && (!id || id === this.userId)) {
      id = event.recvId;
    }
    const message = event.message;
    if (message && sender && !message.position && this.userId) {
      message.position = sender === this.userId && message.senderType !== 3 ? 'right' : 'left';
    }
    let target = this.chats.get(`${type}:${id}`);
    if (event.msgId && (event.command !== 'push_message' || !type || event.message?.recalled)) {
      // Edits, recalls and stream fragments may have no sender or chat type.
      if (!target) {
        const chats = Array.from(this.chats.values());
        const matches = chats.filter(chat => !!chat.store.find(event.msgId));
        const candidates = matches.length ? matches : chats.filter(chat => chat.chat.chatId === id);
        if (candidates.length === 1) {
          target = candidates[0];
          id = target.chat.chatId;
        }
      }
    }
    target?.receive(event);
    if (event.command === 'push_message' && message && id && type && this.userId) {
      const known = this.conversations.items.find(item => item.chatType === type && item.chatId === id);
      const openChat = target && target.chat.chatType === type && target.chat.chatId === id ? target.chat : undefined;
      const chat = known ?? openChat;
      const name = chat?.name || (type === 2 ? '群聊' : (message.nickname || id));
      notifications.notify({
        chatId: id, chatType: type, name: name,
        avatarUrl: known?.avatarUrl || openChat?.avatarUrl || (type !== 2 && message.senderId === id ? message.avatarUrl : ''),
        noNotify: chat?.noNotify ?? false, selfId: this.userId, message: message
      }).catch(() => {});
    }
    if (event.command !== 'stream_message' || !target) {
      this.conversations.invalidate(id);
    }
  }

  dispose(): void {
    this.stopped = true;
    this.session.dispose();
    this.conversations.dispose();
    this.chats.forEach(chat => { chat.dispose(); });
    this.chats.clear();
  }
}
