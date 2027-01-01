import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface UserSaveUserRemarksRequest {
  friendId: string;
  name: string;
  phone: string;
  others: string;
}

export class SaveUserRemarks extends ServiceEndpoint<UserSaveUserRemarksRequest, void> {
  readonly path: string = '/v1/user/save-user-remarks';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
