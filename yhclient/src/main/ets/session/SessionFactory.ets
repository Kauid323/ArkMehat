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

  create(accountId: string, token: string): AccountSession {
    return new AccountSession(accountId, token, this.provider.create());
  }
}
