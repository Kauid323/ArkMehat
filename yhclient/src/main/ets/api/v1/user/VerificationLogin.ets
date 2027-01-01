import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface UserVerificationLoginRequest {
  mobile: string;
  captcha: string;
  deviceId: string;
  platform: string;
}

export interface UserVerificationLoginResult {
  token?: string;
}

export class VerificationLogin extends DataEndpoint<UserVerificationLoginRequest, UserVerificationLoginResult> {
  readonly path: string = '/v1/user/verification-login';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.None;
}
