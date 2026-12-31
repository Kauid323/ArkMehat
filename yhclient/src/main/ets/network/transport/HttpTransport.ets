import type { CancelToken, HttpMethod } from '../RequestContext';

export interface TransportRequest {
  url: string;
  method: HttpMethod;
  headers: Record<string, string>;
  body: Uint8Array;
  timeoutMs: number;
  cancelToken: CancelToken;
}

export interface TransportResponse {
  statusCode: number;
  body: Uint8Array;
}

export interface HttpTransport {
  send(request: TransportRequest): Promise<TransportResponse>;
}

export interface TransportProvider {
  create(): HttpTransport;
}
