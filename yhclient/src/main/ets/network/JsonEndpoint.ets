import { ApiClient } from './ApiClient';
import { ApiError, ApiErrorKind } from './ApiError';
import { AuthPolicy, HttpMethod } from './RequestContext';
import type { ResponseDecoder } from './RequestContext';
import { decodeUtf8, encodeUtf8 } from '../protocol/Utf8';

export abstract class JsonEndpoint<Req, Wire, Res> implements ResponseDecoder<Res> {
  protected readonly client: ApiClient;
  abstract readonly path: string;
  abstract readonly method: HttpMethod;
  abstract readonly auth: AuthPolicy;

  constructor(client: ApiClient) {
    this.client = client;
  }

  abstract mapResponse(response: Wire): Res;

  decode(bytes: Uint8Array): Res {
    return this.mapResponse(JSON.parse(decodeUtf8(bytes)) as Wire);
  }

  async execute(request: Req): Promise<Res> {
    let body: Uint8Array;
    try {
      body = encodeUtf8(JSON.stringify(request));
    } catch (error) {
      throw new ApiError(ApiErrorKind.Encode, '请求编码失败');
    }
    return this.client.send<Res>(this.path, this.method, body, this.auth, 'application/json', this);
  }
}
