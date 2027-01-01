import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupMsgTypeLimitRequest {
  groupId: string;
  type: string;
}

export class MsgTypeLimit extends ServiceEndpoint<GroupMsgTypeLimitRequest, void> {
  readonly path: string = '/v1/group/msg-type-limit';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
