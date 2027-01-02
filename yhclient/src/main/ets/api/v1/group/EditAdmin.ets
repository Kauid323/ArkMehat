import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupEditAdminRequest {
  groupId: string;
  userId: string;
  admin: number;
}

export class EditAdmin extends ServiceEndpoint<GroupEditAdminRequest, void> {
  readonly path: string = '/v1/group/edit-admin';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
