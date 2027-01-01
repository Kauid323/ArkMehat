import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface UserCancelUserRequest {
  phone: string;
  email: string;
  captcha: string;
}

export class CancelUser extends ServiceEndpoint<UserCancelUserRequest, void> {
  readonly path: string = '/v1/user/cancel-user';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
