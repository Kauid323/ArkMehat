import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupTagCreateRequest {
  groupId: string;
  tag: string;
  color: string;
  desc: string;
  sort: number;
}

export class Create extends ServiceEndpoint<GroupTagCreateRequest, void> {
  readonly path: string = '/v1/group-tag/create';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
