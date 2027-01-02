export enum RequestTarget {
  Chat,
  Cdn,
  Upload,
  Web,
  Query
}

export enum HttpMethod {
  GET = 'GET',
  POST = 'POST'
}

export enum AuthPolicy {
  None = 'none',
  Required = 'required'
}

export class CancelToken {
  private cancelled: boolean = false;
  private listeners: Array<() => void> = [];

  isCancelled(): boolean {
    return this.cancelled;
  }

  onCancel(listener: () => void): void {
    if (this.cancelled) {
      listener();
      return;
    }
    this.listeners.push(listener);
  }

  offCancel(listener: () => void): void {
    const index = this.listeners.indexOf(listener);
    if (index >= 0) {
      this.listeners.splice(index, 1);
    }
  }

  cancel(): void {
    if (this.cancelled) {
      return;
    }
    this.cancelled = true;
    const current = this.listeners.slice();
    this.listeners = [];
    for (let i = 0; i < current.length; i++) {
      current[i]();
    }
  }
}

export interface ResponseDecoder<T> {
  decode(bytes: Uint8Array): T;
  decodeBatch?(bytes: Uint8Array): Promise<T>;
}

export class RequestContext {
  readonly path: string;
  readonly method: HttpMethod;
  readonly auth: AuthPolicy;
  readonly cancelToken: CancelToken;

  constructor(path: string, method: HttpMethod, auth: AuthPolicy, cancelToken: CancelToken) {
    this.path = path;
    this.method = method;
    this.auth = auth;
    this.cancelToken = cancelToken;
  }
}
