import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupMemberIsRemovedRequest {
  userId: string;
  groupId: string;
}

export class MemberIsRemoved extends ServiceEndpoint<GroupMemberIsRemovedRequest, void> {
  readonly path: string = '/v1/group/member-is-removed';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
