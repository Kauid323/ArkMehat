import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupGagMemberRequest {
  groupId: string;
  userId: string;
  gag: number;
}

export class GagMember extends ServiceEndpoint<GroupGagMemberRequest, void> {
  readonly path: string = '/v1/group/gag-member';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
