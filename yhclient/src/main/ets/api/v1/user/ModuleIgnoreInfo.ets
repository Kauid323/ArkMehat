import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface UserModuleIgnoreInfoRequest {
  deviceId: string;
}

export interface UserModuleIgnoreInfoResultIgnore {
  id?: number;
  userId?: string;
  updateTime?: number;
  deviceId?: string;
  ignore?: string;
}

export interface UserModuleIgnoreInfoResult {
  ignore?: UserModuleIgnoreInfoResultIgnore;
}

export class ModuleIgnoreInfo extends DataEndpoint<UserModuleIgnoreInfoRequest, UserModuleIgnoreInfoResult> {
  readonly path: string = '/v1/user/module-ignore-info';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
