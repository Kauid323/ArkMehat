import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface UserBingEmailRequest {
  email: string;
  captcha: string;
}

export class BingEmail extends ServiceEndpoint<UserBingEmailRequest, void> {
  readonly path: string = '/v1/user/bing-email';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
