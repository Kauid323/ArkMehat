import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupInviteRequest {
  chatId: string;
  chatType: number;
  groupId: string;
}

export class Invite extends ServiceEndpoint<GroupInviteRequest, void> {
  readonly path: string = '/v1/group/invite';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
