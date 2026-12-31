import { ApiClient } from '../../network/ApiClient';
import { ApiError, ApiErrorKind } from '../../network/ApiError';
import { AuthPolicy, HttpMethod, RequestTarget } from '../../network/RequestContext';
import type { ResponseDecoder } from '../../network/RequestContext';

export interface AvatarRequest {
  url: string;
}

export interface AvatarResult {
  content: ArrayBuffer;
}

export class Avatar implements ResponseDecoder<AvatarResult> {
  readonly method: HttpMethod = HttpMethod.GET;
  readonly auth: AuthPolicy = AuthPolicy.None;
  private readonly client: ApiClient;

  constructor(client: ApiClient) {
    this.client = client;
  }

  execute(request: AvatarRequest): Promise<AvatarResult> {
    // This resource has a dynamic CDN URL supplied by the user or conversation response.
    return this.client.send<AvatarResult>(request.url, this.method, new Uint8Array(0), this.auth,
      '', this, RequestTarget.Avatar);
  }

  decode(bytes: Uint8Array): AvatarResult {
    if (bytes.length === 0) {
      throw new ApiError(ApiErrorKind.Decode, '头像内容为空');
    }
    return { content: bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength) as ArrayBuffer };
  }
}
