import { VerificationLogin } from '../api/v1/user/VerificationLogin';
import { UserGetToken } from '../api/v1/web/UserGetToken';
import { PublicApi } from '../api/PublicApi';
import { UserApi } from '../api/v1/user/UserApi';
import { clearLogin, readLogin, saveLogin } from './SessionVault';
import { LoginApi } from '../api/v1/user/LoginApi';
import { ApiClient } from '../network/ApiClient';
import { ApiError, ApiErrorKind } from '../network/ApiError';
import { HostConfig } from '../network/HostConfig';
import type { SessionScope } from './SessionScope';
import { AccountSession } from './AccountSession';
import { NativeTransportProvider } from '../network/transport/NativeHttpTransport';
import type { TransportProvider } from '../network/transport/HttpTransport';

export class SessionFactory {
  remembered: boolean = false;
  private readonly provider: TransportProvider;

  constructor(provider?: TransportProvider) {
    if (provider !== undefined) {
      this.provider = provider;
    } else {
      this.provider = new NativeTransportProvider();
    }
  }

  publicApi(): PublicApi {
    return new PublicApi(new ApiClient(HostConfig.CHAT, '', this.provider.create()));
  }

  async loginWithVerification(mobile: string, captcha: string, deviceId: string,
    remember: boolean = false): Promise<SessionScope> {
    const client = new ApiClient(HostConfig.CHAT, '', this.provider.create());
    try {
      const result = await new VerificationLogin(client).execute({
        mobile: mobile.trim(), captcha: captcha.trim(), deviceId: deviceId, platform: 'harmonyos'
      });
      if (!result || typeof result.token !== 'string' || !result.token.trim()) {
        throw new ApiError(ApiErrorKind.Decode, '登录响应缺少凭据');
      }
      return await this.loginWithToken(result.token, remember);
    } finally {
      client.dispose();
    }
  }

  async loginWithWebToken(token: string, remember: boolean = false): Promise<SessionScope> {
    const client = new ApiClient(HostConfig.CHAT, '', this.provider.create());
    try {
      const result = await new UserGetToken(client).execute({ token: token });
      if (!result || typeof result.token !== 'string' || !result.token.trim()) {
        throw new ApiError(ApiErrorKind.Decode, '登录响应缺少凭据');
      }
      return await this.loginWithToken(result.token, remember);
    } finally {
      client.dispose();
    }
  }

  async loginWithEmail(email: string, password: string, deviceId: string,
    remember: boolean = false): Promise<SessionScope> {
    const address = email.trim();
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(address) || password.length === 0 || deviceId.trim().length === 0) {
      throw new ApiError(ApiErrorKind.Auth, '请输入有效的邮箱和密码');
    }
    const client = new ApiClient(HostConfig.CHAT, '', this.provider.create());
    try {
      const data = await new LoginApi(client).emailLogin.execute({
        email: address, password: password, deviceId: deviceId, platform: 'harmonyos'
      });
      const id = typeof data.userId === 'string' ? data.userId.trim() : '';
      return await this.open(id.length > 0 ? id : address, data.token, remember);
    } finally {
      client.dispose();
    }
  }

  async loginWithToken(token: string, remember: boolean = false): Promise<SessionScope> {
    const client = new ApiClient(HostConfig.CHAT, token, this.provider.create());
    try {
      const info = await new UserApi(client).info.execute();
      return await this.open(info.userId, token, remember);
    } finally {
      client.dispose();
    }
  }

  private async open(accountId: string, token: string, remember: boolean): Promise<SessionScope> {
    const session = this.create(accountId, token);
    this.remembered = false;
    if (remember) {
      try {
        await saveLogin(accountId, token);
        this.remembered = true;
      } catch (error) {
        // A device with unavailable secure storage can still use an in-memory session.
        this.remembered = false;
      }
    }
    return session;
  }

  async restore(): Promise<SessionScope | undefined> {
    const login = await readLogin();
    return login ? this.create(login.accountId, login.token) : undefined;
  }

  async forget(): Promise<void> {
    await clearLogin();
    this.remembered = false;
  }

  create(accountId: string, token: string): SessionScope {
    return new AccountSession(accountId, token, this.provider.create());
  }
}
