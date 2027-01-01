import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupSwitchRequest {
  groupId: string;
  hide: number;
}

export class Switch extends ServiceEndpoint<GroupSwitchRequest, void> {
  readonly path: string = '/v1/group/switch';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
