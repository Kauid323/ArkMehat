import { YunhuSocket } from '../network/YunhuSocket';
import type { LiveListener } from '../network/YunhuSocket';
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
  private readonly live: YunhuSocket;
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
    this.live = new YunhuSocket(token, async (): Promise<string> => {
      return accountId.includes('@') ? (await this.api.user.info.execute()).userId : accountId;
    });
  }

  startLive(deviceId: string, listener: LiveListener): void {
    if (this.active) {
      this.live.start(deviceId, listener);
    }
  }

  sendDraft(chatId: string, input: string): Promise<boolean> {
    return this.active ? this.live.sendDraft(chatId, input) : Promise.resolve(false);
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
    this.live.dispose();
    this.client.dispose();
  }
}
