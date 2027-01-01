import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupEditGroupKeywordRequest {
  groupId: string;
  keyword: string;
}

export class EditGroupKeyword extends ServiceEndpoint<GroupEditGroupKeywordRequest, void> {
  readonly path: string = '/v1/group/edit-group-keyword';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
