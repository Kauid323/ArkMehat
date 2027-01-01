import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface UserBanAppealRequest {
  reason: string;
  userId: string;
}

export class BanAppeal extends ServiceEndpoint<UserBanAppealRequest, void> {
  readonly path: string = '/v1/user/ban-appeal';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.None;
}
