import { ApiClient } from '../../network/ApiClient';
import { ApiError, ApiErrorKind } from '../../network/ApiError';
import { AuthPolicy, HttpMethod, RequestTarget } from '../../network/RequestContext';
import type { ResponseDecoder } from '../../network/RequestContext';

export interface ImageRequest {
  url: string;
}

export interface ImageResult {
  content: ArrayBuffer;
}

export class CdnImage implements ResponseDecoder<ImageResult> {
  readonly method: HttpMethod = HttpMethod.GET;
  readonly auth: AuthPolicy = AuthPolicy.None;
  private readonly client: ApiClient;

  constructor(client: ApiClient) {
    this.client = client;
  }

  execute(request: ImageRequest): Promise<ImageResult> {
    // This resource has a dynamic CDN URL supplied by the user or conversation response.
    return this.client.send<ImageResult>(request.url, this.method, new Uint8Array(0), this.auth,
      '', this, RequestTarget.Cdn);
  }

  decode(bytes: Uint8Array): ImageResult {
    if (bytes.length === 0) {
      throw new ApiError(ApiErrorKind.Decode, '图片内容为空');
    }
    return { content: bytes.buffer.slice(bytes.byteOffset, bytes.byteOffset + bytes.byteLength) as ArrayBuffer };
  }
}
