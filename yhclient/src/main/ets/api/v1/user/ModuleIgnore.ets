import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface UserModuleIgnoreRequest {
  deviceId: string;
  ignore: string;
}

export class ModuleIgnore extends ServiceEndpoint<UserModuleIgnoreRequest, void> {
  readonly path: string = '/v1/user/module-ignore';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
