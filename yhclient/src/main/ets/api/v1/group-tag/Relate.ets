import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupTagRelateRequest {
  userId: string;
  tagGroupId: number;
}

export class Relate extends ServiceEndpoint<GroupTagRelateRequest, void> {
  readonly path: string = '/v1/group-tag/relate';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
