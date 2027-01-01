import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupTagEditRequest {
  id: number;
  groupId: string;
  tag: string;
  color: string;
  desc: string;
  sort: number;
}

export class Edit extends ServiceEndpoint<GroupTagEditRequest, void> {
  readonly path: string = '/v1/group-tag/edit';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
