import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface FriendIgnoreApplyRequest {
  id: number;
  ignore: number;
}

export class IgnoreApply extends ServiceEndpoint<FriendIgnoreApplyRequest, void> {
  readonly path: string = '/v1/friend/ignore-apply';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
