import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface UserGetUserShowAdvResult {
  androidCodeId?: string;
  bottomHeight?: number;
  iosCodeId?: string;
  isShow?: number;
}

export class GetUserShowAdv extends DataEndpoint<void, UserGetUserShowAdvResult> {
  readonly path: string = '/v1/user/get-user-show-adv';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
