import { ApiClient } from './ApiClient';
import { ApiError, ApiErrorKind } from './ApiError';
import { AuthPolicy, HttpMethod, RequestTarget } from './RequestContext';
import type { ResponseDecoder } from './RequestContext';
import { decodeUtf8, encodeUtf8 } from '../protocol/Utf8';

export abstract class JsonEndpoint<Req, Wire, Res> implements ResponseDecoder<Res> {
  protected readonly client: ApiClient;
  readonly target: RequestTarget = RequestTarget.Chat;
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

  requestPath(request: Req): string {
    return this.path;
  }

  requestBody(request: Req): Uint8Array {
    return this.method === HttpMethod.GET || request === undefined ? new Uint8Array(0) : encodeUtf8(JSON.stringify(request));
  }

  async execute(request: Req): Promise<Res> {
    let body: Uint8Array;
    try {
      body = this.requestBody(request);
    } catch (error) {
      throw new ApiError(ApiErrorKind.Encode, '请求编码失败');
    }
    return this.client.send<Res>(this.requestPath(request), this.method, body, this.auth, 'application/json', this, this.target);
  }
}
