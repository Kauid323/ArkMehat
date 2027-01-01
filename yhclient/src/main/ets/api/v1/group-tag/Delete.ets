import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupTagDeleteRequest {
  id: number;
}

export class Delete extends ServiceEndpoint<GroupTagDeleteRequest, void> {
  readonly path: string = '/v1/group-tag/delete';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
