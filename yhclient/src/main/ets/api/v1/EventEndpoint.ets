import { ApiClient } from '../../network/ApiClient';
import { ApiError, ApiErrorKind } from '../../network/ApiError';
import { AuthPolicy, CancelToken, HttpMethod, RequestTarget } from '../../network/RequestContext';
import type { ResponseDecoder } from '../../network/RequestContext';
import { decodeUtf8, encodeUtf8 } from '../../protocol/Utf8';
import { checkJsonResponse } from './JsonResult';
import type { YunhuJsonResponse } from './JsonResult';

export interface ServerEvent {
  event: string;
  data: string;
}

export interface Subscription {
  cancel: () => void;
  finished: Promise<void>;
}

// Split on line boundaries before UTF-8 decoding: a network chunk can bisect a character.
class EventReader implements ResponseDecoder<void> {
  private line: number[] = [];
  private data: string[] = [];
  private event: string = '';
  private size: number = 0;
  private cr: boolean = false;
  private readonly receive: (event: ServerEvent) => void;

  constructor(receive: (event: ServerEvent) => void) {
    this.receive = receive;
  }

  push(bytes: Uint8Array): void {
    for (const byte of bytes) {
      if (++this.size > 4194304) {
        throw new ApiError(ApiErrorKind.Decode, '事件过大');
      }
      if (byte === 13 || byte === 10) {
        if (!this.cr || byte !== 10) {
          this.consume(decodeUtf8(new Uint8Array(this.line)));
          this.line = [];
        }
      } else {
        this.line.push(byte);
      }
      this.cr = byte === 13;
    }
  }

  private consume(line: string): void {
    if (!line) {
      if (this.data.length > 0) {
        this.receive({ event: this.event || 'message', data: this.data.join('\n') });
      }
      this.size = 0;
      this.event = '';
      this.data = [];
    } else if (line.startsWith('data:')) {
      this.data.push(line.slice(5).replace(/^ /, ''));
    } else if (line.startsWith('event:')) {
      this.event = line.slice(6).trim();
    } else if (line.startsWith('{')) {
      checkJsonResponse(JSON.parse(line) as YunhuJsonResponse, '订阅失败');
    }
  }

  decode(bytes: Uint8Array): void {
    this.push(bytes);
    this.push(new Uint8Array([10, 10]));
  }
}

export abstract class EventEndpoint<Req> {
  readonly auth: AuthPolicy = AuthPolicy.Required;
  abstract readonly path: string;
  abstract readonly method: HttpMethod;
  private readonly client: ApiClient;

  constructor(client: ApiClient) {
    this.client = client;
  }

  requestPath(request: Req): string {
    return this.path;
  }

  execute(request: Req, receive: (event: ServerEvent) => void): Subscription {
    const token = new CancelToken();
    let completed = false;
    const reader = new EventReader((event: ServerEvent) => {
      if (token.isCancelled()) {
        return;
      }
      if (this.method === HttpMethod.POST && event.data === '[DONE]') {
        completed = true;
        token.cancel();
        return;
      }
      receive(event);
    });
    const body = this.method === HttpMethod.GET ? new Uint8Array(0) : encodeUtf8(JSON.stringify(request));
    const finished = this.client.send<void>(this.requestPath(request), this.method, body, this.auth,
      'application/json', reader, RequestTarget.Chat, undefined, token, (bytes: Uint8Array) => { reader.push(bytes); })
      .catch((error: Error) => {
        if (!completed || !(error instanceof ApiError) || error.kind !== ApiErrorKind.Cancelled) {
          throw error;
        }
      });
    return { cancel: () => { token.cancel(); }, finished: finished };
  }
}
