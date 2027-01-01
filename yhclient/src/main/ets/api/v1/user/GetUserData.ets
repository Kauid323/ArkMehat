import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface UserGetUserDataResultData {
  id?: number;
  userId?: string;
  lastLoginTime?: number;
  update_time?: number;
  introduction?: string;
  gender?: number;
  birthday?: number;
  province?: string;
  city?: string;
  district?: string;
  locationCode?: string;
}

export interface UserGetUserDataResult {
  data?: UserGetUserDataResultData;
}

export class GetUserData extends DataEndpoint<void, UserGetUserDataResult> {
  readonly path: string = '/v1/user/get-user-data';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
