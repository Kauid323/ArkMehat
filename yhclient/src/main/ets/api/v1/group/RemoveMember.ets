import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupRemoveMemberRequest {
  groupId: string;
  userId: string;
}

export class RemoveMember extends ServiceEndpoint<GroupRemoveMemberRequest, void> {
  readonly path: string = '/v1/group/remove-member';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
