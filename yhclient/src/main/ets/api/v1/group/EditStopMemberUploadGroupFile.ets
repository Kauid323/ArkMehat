import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupEditStopMemberUploadGroupFileRequest {
  groupId: string;
  stopMemberUploadGroupFile: number;
}

export class EditStopMemberUploadGroupFile extends ServiceEndpoint<GroupEditStopMemberUploadGroupFileRequest, void> {
  readonly path: string = '/v1/group/edit-stop-member-upload-group-file';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
