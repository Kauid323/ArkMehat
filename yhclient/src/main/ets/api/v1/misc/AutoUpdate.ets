import { ApiClient } from '../../../network/ApiClient';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { decodeUtf8 } from '../../../protocol/Utf8';

export interface MiscAutoUpdateRequest {
  platform: string;
  userId: string;
}

export class AutoUpdate {
  readonly method: HttpMethod = HttpMethod.GET;
  readonly auth: AuthPolicy = AuthPolicy.None;
  readonly path: string = '/v1/misc/auto-update';
  private readonly client: ApiClient;

  constructor(client: ApiClient) {
    this.client = client;
  }

  execute(request: MiscAutoUpdateRequest): Promise<string> {
    const path = this.path + '?platform=' + encodeURIComponent(request.platform) + '&userId=' + encodeURIComponent(request.userId);
    return this.client.send<string>(path, this.method, new Uint8Array(0), this.auth, 'application/rss+xml', this);
  }

  decode(bytes: Uint8Array): string {
    return decodeUtf8(bytes);
  }
}
