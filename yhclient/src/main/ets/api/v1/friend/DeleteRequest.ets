import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface FriendDeleteRequestRequest {
  id: number;
}

export class DeleteRequest extends ServiceEndpoint<FriendDeleteRequestRequest, void> {
  readonly path: string = '/v1/friend/delete-request';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
