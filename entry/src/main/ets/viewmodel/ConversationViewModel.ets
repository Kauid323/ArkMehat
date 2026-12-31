import { ApiError } from 'yhclient';
import type { Conversation, SessionScope } from 'yhclient';

export class ConversationViewModel {
  private session: SessionScope | undefined = undefined;
  private loading: boolean = false;
  private conversations: Conversation[] = [];
  private message: string = '使用云湖账号令牌连接';

  attach(session: SessionScope): void {
    this.session = session;
  }

  detach(): void {
    if (this.session !== undefined) {
      this.session.dispose();
      this.session = undefined;
    }
    this.loading = false;
  }

  isLoading(): boolean {
    return this.loading;
  }

  getConversations(): Conversation[] {
    return this.conversations;
  }

  getMessage(): string {
    return this.message;
  }

  async load(): Promise<void> {
    if (this.session === undefined) {
      this.message = '尚未登录';
      return;
    }
    if (!this.session.isActive()) {
      this.message = '会话已失效';
      return;
    }
    const session = this.session;
    const generation = session.generation();
    this.loading = true;
    this.message = '正在连接云湖…';
    try {
      const result = await session.api.conversation.list.execute({ page: 1, size: 30 });
      if (!session.isActive() || session.generation() !== generation) {
        return;
      }
      this.conversations = result.conversations;
      this.message = `已加载 ${result.conversations.length} 个会话`;
    } catch (error) {
      if (!session.isActive() || session.generation() !== generation) {
        return;
      }
      if (error instanceof ApiError) {
        this.message = error.message;
      } else {
        this.message = '连接失败，请检查网络和 token';
      }
    } finally {
      if (session.isActive() && session.generation() === generation) {
        this.loading = false;
      }
    }
  }
}
