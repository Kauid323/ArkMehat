import { http } from '@kit.NetworkKit';
import { ApiError, ApiErrorKind } from '../ApiError';
import { HttpMethod } from '../RequestContext';
import type { HttpTransport, TransportProvider, TransportRequest, TransportResponse } from './HttpTransport';

export class NativeHttpTransport implements HttpTransport {
  async send(request: TransportRequest): Promise<TransportResponse> {
    if (request.cancelToken.isCancelled()) {
      throw new ApiError(ApiErrorKind.Cancelled, '请求已取消');
    }
    const client = http.createHttp();
    let cancelled = false;
    let destroyed = false;
    const destroyClient = () => {
      if (!destroyed) {
        destroyed = true;
        client.destroy();
      }
    };
    const cancelListener = () => {
      cancelled = true;
      destroyClient();
    };
    request.cancelToken.onCancel(cancelListener);
    try {
      const options: http.HttpRequestOptions = {
        usingCache: false,
        method: this.mapMethod(request.method),
        header: request.headers,
        connectTimeout: request.timeoutMs,
        readTimeout: request.timeoutMs,
        expectDataType: http.HttpDataType.ARRAY_BUFFER
      };
      const form = request.form;
      if (form) {
        client.on('dataSendProgress', (info: http.DataSendProgressInfo) => {
          if (!cancelled && info.totalSize > 0) {
            form.onProgress?.(Math.min(99, Math.floor(100 * info.sendSize / info.totalSize)));
          }
        });
        options.multiFormDataList = [
          { name: 'token', contentType: 'text/plain', data: form.ticket },
          { name: 'key', contentType: 'text/plain', data: form.key },
          { name: 'file', contentType: form.mime, filePath: form.path, remoteFileName: form.key.split('/').pop() }
        ];
      } else if (request.method === HttpMethod.POST) {
        options.extraData = request.body.buffer.slice(
          request.body.byteOffset,
          request.body.byteOffset + request.body.byteLength
        ) as ArrayBuffer;
      }
      if (request.onChunk) {
        return await new Promise<TransportResponse>((resolve, reject) => {
          let status = 0;
          let ended = false;
          const finish = () => {
            if (ended && status > 0) {
              resolve({ statusCode: status, body: new Uint8Array(0) });
            }
          };
          request.cancelToken.onCancel(() => { reject(new ApiError(ApiErrorKind.Cancelled, '订阅已取消')); });
          client.on('dataReceive', (data: ArrayBuffer) => {
            if (!cancelled) {
              try {
                request.onChunk?.(new Uint8Array(data));
              } catch (error) {
                reject(error instanceof ApiError ? error : new ApiError(ApiErrorKind.Decode, '事件解析失败'));
              }
            }
          });
          client.on('dataEnd', () => {
            ended = true;
            finish();
          });
          options.readTimeout = 60000;
          client.requestInStream(request.url, options).then((code: number) => {
            status = code;
            finish();
          }).catch((error: Error) => { reject(error); });
        });
      }
      const response = await client.request(request.url, options);
      if (cancelled || request.cancelToken.isCancelled()) {
        throw new ApiError(ApiErrorKind.Cancelled, '请求已取消');
      }
      if (!(response.result instanceof ArrayBuffer)) {
        throw new ApiError(ApiErrorKind.Decode, '响应不是二进制数据');
      }
      const buffer = response.result as ArrayBuffer;
      return { statusCode: response.responseCode, body: new Uint8Array(buffer) };
    } catch (error) {
      if (cancelled) {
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
    } finally {
      request.cancelToken.offCancel(cancelListener);
      destroyClient();
    }
  }

  private mapMethod(method: HttpMethod): http.RequestMethod {
    if (method === HttpMethod.GET) {
      return http.RequestMethod.GET;
    }
    return http.RequestMethod.POST;
  }
}

export class NativeTransportProvider implements TransportProvider {
  create(): HttpTransport {
    return new NativeHttpTransport();
  }
}
