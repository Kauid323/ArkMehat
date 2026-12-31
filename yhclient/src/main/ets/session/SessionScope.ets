import type { YunhuApi } from '../api/YunhuApi';

export interface SessionScope {
  readonly accountId: string;
  readonly api: YunhuApi;
  isActive(): boolean;
  generation(): number;
  dispose(): void;
}
