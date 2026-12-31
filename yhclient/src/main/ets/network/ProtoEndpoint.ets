import { decodeUtf8 } from '../protocol/Utf8';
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

  abstract decodeProto(bytes: Uint8Array): Res;

  decode(bytes: Uint8Array): Res {
    // The gateway can return a JSON error instead of a Protobuf envelope.
    if (bytes[0] === 0x7B) {
      const error = JSON.parse(decodeUtf8(bytes)) as Record<string, Object>;
      const code = error['code'];
      if (typeof code === 'number' && code !== 1) {
        const kind = code === -101 || code === 2 ? ApiErrorKind.Auth : ApiErrorKind.Business;
        throw new ApiError(kind, String(error['msg'] ?? '请求失败'), 0, code);
      }
    }
    return this.decodeProto(bytes);
  }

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
