import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupAgreeInviteRequest {
  id: number;
  agree: number;
}

export class AgreeInvite extends ServiceEndpoint<GroupAgreeInviteRequest, void> {
  readonly path: string = '/v1/group/agree-invite';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
