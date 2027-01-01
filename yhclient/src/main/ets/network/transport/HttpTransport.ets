import type { CancelToken, HttpMethod } from '../RequestContext';

export interface UploadForm {
  onProgress?: (percent: number) => void;
  ticket: string;
  key: string;
  mime: string;
  path: string;
}

export interface TransportRequest {
  form?: UploadForm;
  onChunk?: (bytes: Uint8Array) => void;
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
