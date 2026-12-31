import { ApiError, ApiErrorKind } from 'yhclient';
import type { Conversation, SessionScope } from 'yhclient';

export class ConversationViewModel {
  private session: SessionScope | undefined = undefined;
  private page: number = 0;
  private readonly pageSize: number = 30;
  conversations: Conversation[] = [];
  message: string = '';
  hasMore: boolean = false;
  expired: boolean = false;
  loading: boolean = false;

  attach(session: SessionScope): void {
    this.detach();
    this.session = session;
  }

  detach(): void {
    this.session?.dispose();
    this.session = undefined;
    this.page = 0;
    this.conversations = [];
    this.message = '';
    this.hasMore = false;
    this.expired = false;
    this.loading = false;
  }

  async load(append: boolean = false): Promise<void> {
    const session = this.session;
    if (!session || !session.isActive() || this.loading || (append && !this.hasMore)) {
      return;
    }
    const page = append ? this.page + 1 : 1;
    this.loading = true;
    try {
      const result = await session.api.conversation.list.execute({ page: page, size: this.pageSize });
      if (this.session !== session || !session.isActive()) {
        return;
      }
      const items = append ? this.conversations.slice() : [];
      const seen = new Set<string>();
      for (const item of items) {
        seen.add(`${item.chatType}:${item.chatId}`);
      }
      const previous = items.length;
      for (const item of result.conversations) {
        const key = `${item.chatType}:${item.chatId}`;
        if (!seen.has(key)) {
          items.push(item);
          seen.add(key);
        }
      }
      this.conversations = items;
      this.page = page;
      this.hasMore = items.length > previous && (result.total > 0 ? items.length < result.total :
        result.conversations.length === this.pageSize);
      this.message = '';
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
