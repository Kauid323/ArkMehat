import { HostConfig } from './HostConfig';
import { ApiError, ApiErrorKind } from './ApiError';
import { AuthPolicy, CancelToken, HttpMethod, RequestContext, RequestTarget } from './RequestContext';
import type { ResponseDecoder } from './RequestContext';
import type { HttpTransport, TransportRequest, TransportResponse, UploadForm } from './transport/HttpTransport';

export class ApiClient {
  private readonly baseUrl: string;
  private readonly transport: HttpTransport;
  private readonly timeoutMs: number;
  private readonly activeRequests: Array<CancelToken> = [];
  private token: string;
  private disposed: boolean = false;

  constructor(baseUrl: string, token: string, transport: HttpTransport, timeoutMs: number = 15000) {
    this.baseUrl = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    this.token = token.trim();
    this.transport = transport;
    this.timeoutMs = timeoutMs;
  }

  async send<Res>(path: string, method: HttpMethod, body: Uint8Array, auth: AuthPolicy,
    contentType: string, decoder: ResponseDecoder<Res>, target: RequestTarget = RequestTarget.Chat,
    form?: UploadForm, cancellation?: CancelToken, onChunk?: (bytes: Uint8Array) => void): Promise<Res> {
    if (this.disposed) {
      throw new ApiError(ApiErrorKind.Cancelled, '会话已释放');
    }
    const cancelToken = cancellation ?? new CancelToken();
    this.activeRequests.push(cancelToken);
    const context = new RequestContext(path, method, auth, cancelToken);
    try {
      const headers: Record<string, string> = {};
      const service = target === RequestTarget.Chat || target === RequestTarget.Web;
      const base = target === RequestTarget.Web ? 'https://chat-web-go.jwzhd.com' : this.baseUrl;
      const isCdn = target === RequestTarget.Cdn;
      const upload = target === RequestTarget.Upload;
      if (isCdn) {
        headers['Referer'] = HostConfig.CDN_REFERER;
      } else {
        headers['Content-Type'] = contentType;
      }
      if (service && context.auth === AuthPolicy.Required) {
        if (this.token.length === 0) {
          throw new ApiError(ApiErrorKind.Auth, '缺少认证凭据');
        }
        headers['token'] = this.token;
      }
      if (onChunk) {
        headers['Accept'] = 'text/event-stream';
      }
      const request: TransportRequest = {
        url: upload ? HostConfig.uploadUrl(context.path) : isCdn ? HostConfig.cdnUrl(context.path) :
          target === RequestTarget.Query ? context.path : base + context.path,
        method: context.method,
        headers: headers,
        body: body,
        form: form,
        onChunk: onChunk,
        timeoutMs: upload ? 180000 : this.timeoutMs,
        cancelToken: cancelToken
      };
      const response = await this.sendTransport(request);
      if (this.disposed || cancelToken.isCancelled()) {
        throw new ApiError(ApiErrorKind.Cancelled, '请求已取消');
      }
      if (service && response.statusCode === 401) {
        throw new ApiError(ApiErrorKind.Auth, '登录已失效，请重新登录', 401);
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw new ApiError(ApiErrorKind.Http, `HTTP ${response.statusCode}`, response.statusCode);
      }
      try {
        // Single-message lookups and JSON gateway errors avoid a worker hop.
        if (decoder.decodeBatch && response.body.length >= 1024 && response.body[0] !== 0x7B) {
          const result = await decoder.decodeBatch(response.body);
          if (this.disposed || cancelToken.isCancelled()) {
            throw new ApiError(ApiErrorKind.Cancelled, '请求已取消');
          }
          return result;
        }
        return decoder.decode(response.body);
      } catch (error) {
        if (error instanceof ApiError) {
          throw error;
        }
        throw new ApiError(ApiErrorKind.Decode, '响应格式不正确');
      }
    } finally {
      const index = this.activeRequests.indexOf(cancelToken);
      if (index >= 0) {
        this.activeRequests.splice(index, 1);
      }
    }
  }

  private async sendTransport(request: TransportRequest): Promise<TransportResponse> {
    try {
      return await this.transport.send(request);
    } catch (error) {
      if (request.cancelToken.isCancelled()) {
        throw new ApiError(ApiErrorKind.Cancelled, '请求已取消');
      }
      if (error instanceof ApiError) {
        throw error;
      }
      const message = error instanceof Error ? error.message : String(error);
      if (message.toLowerCase().indexOf('timeout') >= 0) {
        throw new ApiError(ApiErrorKind.Timeout, '请求超时');
      }
      throw new ApiError(ApiErrorKind.Network, '网络请求失败，请检查网络连接');
    }
  }

  dispose(): void {
    if (this.disposed) {
      return;
    }
    this.disposed = true;
    this.token = '';
    const pending = this.activeRequests.slice();
    this.activeRequests.splice(0, this.activeRequests.length);
    for (let i = 0; i < pending.length; i++) {
      pending[i].cancel();
    }
  }
}
