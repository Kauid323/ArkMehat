import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface UserSaveUserDataRequest {
  introduction: string;
  gender: number;
  birthday: number;
  province: string;
  city: string;
  district: string;
  locationCode: string;
}

export class SaveUserData extends ServiceEndpoint<UserSaveUserDataRequest, void> {
  readonly path: string = '/v1/user/save-user-data';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
