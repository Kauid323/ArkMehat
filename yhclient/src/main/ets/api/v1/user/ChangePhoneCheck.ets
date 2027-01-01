import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface UserChangePhoneCheckRequest {
  phone: string;
  captcha: string;
}

export class ChangePhoneCheck extends ServiceEndpoint<UserChangePhoneCheckRequest, void> {
  readonly path: string = '/v1/user/change-phone-check';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
