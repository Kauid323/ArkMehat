import { ApiError, ApiErrorKind } from 'yhclient';
import type { Conversation, SessionScope } from 'yhclient';

@ObservedV2
export class ConversationViewModel {
  private session: SessionScope | undefined = undefined;
  private readonly pageSize: number = 30;
  private loading: boolean = false;
  @Trace conversations: Conversation[] = [];
  message: string = '';
  expired: boolean = false;

  attach(session: SessionScope): void {
    this.detach();
    this.session = session;
  }

  detach(): void {
    this.session?.dispose();
    this.session = undefined;
    this.conversations = [];
    this.message = '';
    this.expired = false;
    this.loading = false;
  }

  sent(chat: Conversation, text: string): void {
    const current = this.conversations.find(item => item.chatId === chat.chatId && item.chatType === chat.chatType);
    if (current) {
      const updated: Conversation = {
        chatId: current.chatId, chatType: current.chatType, name: current.name, content: text,
        unreadCount: current.unreadCount, isAt: current.isAt, avatarUrl: current.avatarUrl,
        updateTime: current.updateTime, msgTime: Date.now(), noNotify: current.noNotify,
        isVip: current.isVip, chatName: current.chatName, certificationLevel: current.certificationLevel
      };
      this.conversations = this.conversations.map(item => item === current ? updated : item);
    }
  }

  async load(onPage?: (items: Conversation[]) => void): Promise<void> {
    const session = this.session;
    if (!session || !session.isActive() || this.loading) {
      return;
    }
    this.loading = true;
    this.message = '';
    this.expired = false;
    const items: Conversation[] = [];
    const seen = new Set<string>();
    try {
      for (let page = 1; this.session === session && session.isActive(); page++) {
        const result = await session.api.conversation.list.execute({ page: page, size: this.pageSize });
        if (this.session !== session || !session.isActive()) {
          return;
        }
        const previous = items.length;
        for (const item of result.conversations) {
          const key = `${item.chatType}:${item.chatId}`;
          if (!seen.has(key)) {
            seen.add(key);
            items.push(item);
          }
        }
        this.conversations = items.slice();
        onPage?.(this.conversations);
        // Some servers ignore the page number and keep returning the first page.
        if (items.length === previous || (result.total > 0 ? items.length >= result.total :
          result.conversations.length < this.pageSize)) {
          break;
        }
      }
    } catch (error) {
      if (this.session !== session || !session.isActive()) {
        return;
      }
      this.expired = error instanceof ApiError && error.kind === ApiErrorKind.Auth;
      this.message = error instanceof ApiError ? error.message : '加载会话失败，请重试';
    } finally {
      if (this.session === session) {
        this.loading = false;
      }
    }
  }
}
