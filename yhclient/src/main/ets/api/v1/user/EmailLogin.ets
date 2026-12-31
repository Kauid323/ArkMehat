import { ApiClient } from '../../../network/ApiClient';
import { ApiError, ApiErrorKind } from '../../../network/ApiError';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import type { ResponseDecoder } from '../../../network/RequestContext';
import { decodeUtf8, encodeUtf8 } from '../../../protocol/Utf8';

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

export class EmailLogin implements ResponseDecoder<LoginData> {
  private readonly client: ApiClient;

  constructor(client: ApiClient) {
    this.client = client;
  }

  execute(email: string, password: string, deviceId: string): Promise<LoginData> {
    const request: EmailLoginRequest = { email: email, password: password, deviceId: deviceId, platform: 'harmonyos' };
    return this.client.send<LoginData>('/v1/user/email-login', HttpMethod.POST,
      encodeUtf8(JSON.stringify(request)), AuthPolicy.None, 'application/json', this);
  }

  decode(bytes: Uint8Array): LoginData {
    const response = JSON.parse(decodeUtf8(bytes)) as LoginResponse;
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
