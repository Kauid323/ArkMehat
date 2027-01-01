import { ApiError, ApiErrorKind } from '../../network/ApiError';

export interface YunhuJsonResponse {
  code: number;
  msg?: string;
}

export function checkJsonResponse(response: YunhuJsonResponse, action: string): void {
  if (response.code === 1) {
    return;
  }
  throw new ApiError(response.code === 2 ? ApiErrorKind.Auth : ApiErrorKind.Business,
    response.msg || action, 0, response.code);
}
