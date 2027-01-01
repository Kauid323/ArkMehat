import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface UserBingPhoneRequest {
  phone: string;
  captcha: string;
}

export class BingPhone extends ServiceEndpoint<UserBingPhoneRequest, void> {
  readonly path: string = '/v1/user/bing-phone';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
