import { ApiError, ApiErrorKind } from '../../network/ApiError';

export interface YunhuJsonResponse {
  code: number;
  msg?: string;
}

export function checkJsonResponse(response: YunhuJsonResponse, action: string): void {
  if (!response || typeof response.code !== 'number') {
    throw new ApiError(ApiErrorKind.Decode, '响应缺少业务状态');
  }
  if (response.code === 1) {
    return;
  }
  throw new ApiError(response.code === 2 || response.code === -101 ? ApiErrorKind.Auth : ApiErrorKind.Business,
    response.msg || action, 0, response.code);
}
