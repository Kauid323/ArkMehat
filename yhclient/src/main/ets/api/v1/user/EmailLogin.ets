import { JsonEndpoint } from '../../../network/JsonEndpoint';
import { ApiError, ApiErrorKind } from '../../../network/ApiError';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

interface EmailLoginRequest {
  email: string;
  password: string;
  deviceId: string;
  platform: string;
}

interface LoginData {
  token: string;
  userId?: string;
  banReason?: string;
}

interface LoginResponse {
  code: number;
  msg?: string;
  data?: LoginData;
}

export class EmailLogin extends JsonEndpoint<EmailLoginRequest, LoginResponse, LoginData> {
  readonly path: string = '/v1/user/email-login';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.None;

  mapResponse(response: LoginResponse): LoginData {
    if (typeof response.code !== 'number') {
      throw new ApiError(ApiErrorKind.Decode, '无法识别登录响应');
    }
    if (response.code !== 1) {
      const message = typeof response.msg === 'string' && response.msg.length > 0 ? response.msg : '登录失败';
      throw new ApiError(ApiErrorKind.Auth, message, 0, response.code);
    }
    const data = response.data;
    if (data && data.banReason) {
      throw new ApiError(ApiErrorKind.Auth, data.banReason);
    }
    if (!data || typeof data.token !== 'string' || data.token.trim().length === 0) {
      throw new ApiError(ApiErrorKind.Decode, '登录响应缺少凭据');
    }
    return data;
  }
}
