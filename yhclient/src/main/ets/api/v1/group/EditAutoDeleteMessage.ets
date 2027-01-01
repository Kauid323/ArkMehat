import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupEditAutoDeleteMessageRequest {
  groupId: string;
  autoDeleteMessage: number;
}

export class EditAutoDeleteMessage extends ServiceEndpoint<GroupEditAutoDeleteMessageRequest, void> {
  readonly path: string = '/v1/group/edit-auto-delete-message';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
