import { JsonEndpoint } from '../../../network/JsonEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { ApiError, ApiErrorKind } from '../../../network/ApiError';

interface TicketData {
  token: string;
}

interface TicketResponse {
  code: number;
  msg: string;
  data?: TicketData;
}

// Ticket endpoints are private to the upload pipeline; credentials never cross the HAR boundary.
export abstract class UploadTicket extends JsonEndpoint<void, TicketResponse, string> {
  readonly method: HttpMethod = HttpMethod.GET;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  execute(): Promise<string> {
    return this.client.send<string>(this.path, this.method, new Uint8Array(0), this.auth, 'application/json', this);
  }

  mapResponse(response: TicketResponse): string {
    if (typeof response.code !== 'number') {
      throw new ApiError(ApiErrorKind.Decode, '无法解析上传凭证');
    }
    if (response.code !== 1) {
      const kind = response.code === 2 || response.code === -101 ? ApiErrorKind.Auth : ApiErrorKind.Business;
      throw new ApiError(kind, response.msg || '无法获取上传凭证', 0, response.code);
    }
    if (!response.data?.token) {
      throw new ApiError(ApiErrorKind.Decode, '缺少上传凭证');
    }
    return response.data.token;
  }
}
