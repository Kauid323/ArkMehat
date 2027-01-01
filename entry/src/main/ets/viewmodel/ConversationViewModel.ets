import type { Conversation } from 'yhclient';
import { chatKey, ConversationStore } from '../store/ConversationStore';

@ObservedV2
export class ConversationViewModel {
  readonly store: ConversationStore;
  @Trace query: string = '';

  constructor(store: ConversationStore) {
    this.store = store;
  }

  // Plain resolution for synchronous snapshots; @Computed reads can lag one frame behind writes.
  resolve(): Conversation[] {
    const key = this.query.trim().toLowerCase();
    const rows = key ? this.store.items.filter(chat => chat.name.toLowerCase().includes(key) || chat.chatId.includes(key)) : this.store.items;
    const pins = this.store.pinned;
    if (!pins.length) {
      return rows;
    }
    const order = new Map<string, number>();
    pins.forEach((id: string, i: number) => { order.set(id, i); });
    return rows.slice().sort((a, b) => (order.get(chatKey(a)) ?? pins.length) - (order.get(chatKey(b)) ?? pins.length));
  }

  @Computed
  get conversations(): Conversation[] {
    return this.resolve();
  }

  load(): void {
    this.store.refresh();
  }
}
