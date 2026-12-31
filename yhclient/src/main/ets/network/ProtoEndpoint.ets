import { ApiClient } from './ApiClient';
import { ApiError, ApiErrorKind } from './ApiError';
import { AuthPolicy, HttpMethod } from './RequestContext';
import type { ResponseDecoder } from './RequestContext';

export abstract class ProtoEndpoint<Req, Res> implements ResponseDecoder<Res> {
  protected readonly client: ApiClient;
  abstract readonly path: string;
  abstract readonly method: HttpMethod;
  abstract readonly auth: AuthPolicy;

  constructor(client: ApiClient) {
    this.client = client;
  }

  abstract encodeRequest(request: Req): Uint8Array;

  abstract decode(bytes: Uint8Array): Res;

  async execute(request: Req): Promise<Res> {
    let body: Uint8Array;
    try {
      body = this.encodeRequest(request);
    } catch (error) {
      if (error instanceof ApiError) {
        throw error;
      }
      const message = error instanceof Error ? error.message : String(error);
      throw new ApiError(ApiErrorKind.Encode, `请求编码失败：${message}`);
    }
    return this.client.send<Res>(this.path, this.method, body, this.auth, 'application/x-protobuf', this);
  }
}
