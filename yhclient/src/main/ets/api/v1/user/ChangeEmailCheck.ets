import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface UserChangeEmailCheckRequest {
  email: string;
  captcha: string;
}

export class ChangeEmailCheck extends ServiceEndpoint<UserChangeEmailCheckRequest, void> {
  readonly path: string = '/v1/user/change-email-check';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
