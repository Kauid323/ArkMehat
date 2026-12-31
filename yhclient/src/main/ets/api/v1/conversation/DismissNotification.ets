import { JsonEndpoint } from '../../../network/JsonEndpoint';
import { ApiError, ApiErrorKind } from '../../../network/ApiError';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface DismissNotificationRequest {
  chatId: string;
}

interface DismissResponse {
  code: number;
  msg?: string;
}

export class DismissNotification extends JsonEndpoint<DismissNotificationRequest, DismissResponse, void> {
  readonly path: string = '/v1/conversation/dismiss-notification';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  mapResponse(response: DismissResponse): void {
    if (response.code !== 1) {
      throw new ApiError(response.code === 2 ? ApiErrorKind.Auth : ApiErrorKind.Business, response.msg || '标记已读失败', 0, response.code);
    }
  }
}
