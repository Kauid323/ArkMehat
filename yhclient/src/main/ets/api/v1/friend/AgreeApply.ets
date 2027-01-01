import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface FriendAgreeApplyRequest {
  id: number;
  agree: number;
}

export class AgreeApply extends ServiceEndpoint<FriendAgreeApplyRequest, void> {
  readonly path: string = '/v1/friend/agree-apply';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
