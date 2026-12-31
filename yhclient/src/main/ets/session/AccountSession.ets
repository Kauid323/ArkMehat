import { ApiClient } from '../network/ApiClient';
import { HostConfig } from '../network/HostConfig';
import type { HttpTransport } from '../network/transport/HttpTransport';
import { YunhuApi } from '../api/YunhuApi';
import type { SessionScope } from './SessionScope';

let nextGeneration: number = 1;

export class AccountSession implements SessionScope {
  readonly accountId: string;
  readonly api: YunhuApi;
  private readonly sessionGeneration: number;
  private readonly client: ApiClient;
  private active: boolean = true;

  constructor(accountId: string, token: string, transport: HttpTransport) {
    if (accountId.trim().length === 0) {
      throw new Error('账号 ID 不能为空');
    }
    if (token.trim().length === 0) {
      throw new Error('认证凭据不能为空');
    }
    this.accountId = accountId;
    this.sessionGeneration = nextGeneration;
    nextGeneration = nextGeneration + 1;
    this.client = new ApiClient(HostConfig.CHAT, token, transport);
    this.api = new YunhuApi(this.client);
  }

  isActive(): boolean {
    return this.active;
  }

  generation(): number {
    return this.sessionGeneration;
  }

  dispose(): void {
    if (!this.active) {
      return;
    }
    this.active = false;
    this.client.dispose();
  }
}
