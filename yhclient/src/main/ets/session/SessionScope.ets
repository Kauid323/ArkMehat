import type { LiveListener } from '../network/YunhuSocket';
import type { YunhuApi } from '../api/YunhuApi';

export interface SessionScope {
  readonly accountId: string;
  readonly api: YunhuApi;
  startLive(deviceId: string, listener: LiveListener): void;
  isActive(): boolean;
  generation(): number;
  dispose(): void;
}
