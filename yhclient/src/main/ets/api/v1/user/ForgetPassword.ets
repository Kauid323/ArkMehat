import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface UserForgetPasswordRequest {
  email: string;
  captcha: string;
  password: string;
}

export class ForgetPassword extends ServiceEndpoint<UserForgetPasswordRequest, void> {
  readonly path: string = '/v1/user/forget-password';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.None;
}
