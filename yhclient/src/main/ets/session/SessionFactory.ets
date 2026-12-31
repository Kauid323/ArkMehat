import { EmailLogin } from '../api/v1/user/EmailLogin';
import { ApiClient } from '../network/ApiClient';
import { ApiError, ApiErrorKind } from '../network/ApiError';
import { HostConfig } from '../network/HostConfig';
import type { SessionScope } from './SessionScope';
import { AccountSession } from './AccountSession';
import { NativeTransportProvider } from '../network/transport/NativeHttpTransport';
import type { TransportProvider } from '../network/transport/HttpTransport';

export class SessionFactory {
  private readonly provider: TransportProvider;

  constructor(provider?: TransportProvider) {
    if (provider !== undefined) {
      this.provider = provider;
    } else {
      this.provider = new NativeTransportProvider();
    }
  }

  async loginWithEmail(email: string, password: string, deviceId: string): Promise<SessionScope> {
    const address = email.trim();
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(address) || password.length === 0 || deviceId.trim().length === 0) {
      throw new ApiError(ApiErrorKind.Auth, '请输入有效的邮箱和密码');
    }
    const client = new ApiClient(HostConfig.CHAT, '', this.provider.create());
    try {
      const data = await new EmailLogin(client).execute(address, password, deviceId);
      const id = typeof data.userId === 'string' ? data.userId.trim() : '';
      return this.create(id.length > 0 ? id : address, data.token);
    } finally {
      client.dispose();
    }
  }

  create(accountId: string, token: string): SessionScope {
    return new AccountSession(accountId, token, this.provider.create());
  }
}
