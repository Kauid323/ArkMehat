import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { RequestTarget } from '../../../network/RequestContext';

export interface WebUserInfoResultUser {
  userId?: string;
  nickname?: string;
  phone?: string;
  avatarId?: string;
  avatarUrl?: string;
  goldCoinAmount?: number;
}

export interface WebUserInfoResult {
  user?: WebUserInfoResultUser;
}

export class UserInfo extends DataEndpoint<void, WebUserInfoResult> {
  readonly path: string = '/v1/user/info';
  readonly method: HttpMethod = HttpMethod.GET;
  readonly auth: AuthPolicy = AuthPolicy.Required;
  readonly target: RequestTarget = RequestTarget.Web;
}
