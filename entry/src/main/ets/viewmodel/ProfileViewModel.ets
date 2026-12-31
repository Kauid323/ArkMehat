import { ApiError, ApiErrorKind } from 'yhclient';
import type { SessionScope, UserInfo } from 'yhclient';

export class ProfileViewModel {
  private session: SessionScope | undefined = undefined;
  info: UserInfo | undefined = undefined;
  message: string = '';
  expired: boolean = false;

  attach(session: SessionScope): void {
    this.detach();
    this.session = session;
  }

  detach(): void {
    this.session = undefined;
    this.info = undefined;
    this.message = '';
    this.expired = false;
  }

  async load(): Promise<void> {
    const session = this.session;
    if (!session || !session.isActive()) {
      return;
    }
    this.expired = false;
    this.message = '';
    try {
      const info = await session.api.user.info.execute();
      if (this.session === session && session.isActive()) {
        this.info = info;
      }
    } catch (error) {
      if (this.session !== session || !session.isActive()) {
        return;
      }
      this.expired = error instanceof ApiError && error.kind === ApiErrorKind.Auth;
      this.message = error instanceof ApiError ? error.message : '个人信息加载失败';
    }
  }
}
