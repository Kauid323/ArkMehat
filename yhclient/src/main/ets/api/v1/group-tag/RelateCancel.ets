import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupTagRelateCancelRequest {
  userId: string;
  tagGroupId: number;
}

export class RelateCancel extends ServiceEndpoint<GroupTagRelateCancelRequest, void> {
  readonly path: string = '/v1/group-tag/relate-cancel';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
