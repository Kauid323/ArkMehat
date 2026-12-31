import type { Conversation } from 'yhclient';
import { ConversationStore } from '../store/ConversationStore';

@ObservedV2
export class ConversationViewModel {
  readonly store: ConversationStore;
  @Trace query: string = '';

  constructor(store: ConversationStore) {
    this.store = store;
  }

  @Computed
  get conversations(): Conversation[] {
    const key = this.query.trim().toLowerCase();
    if (!key) {
      return this.store.items;
    }
    return this.store.items.filter(chat => chat.name.toLowerCase().includes(key) || chat.chatId.includes(key));
  }

  load(): void {
    this.store.refresh();
  }
}
