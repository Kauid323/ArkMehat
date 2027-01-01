import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface UserDeviceOfflineRequest {
  deviceId: string;
}

export class DeviceOffline extends ServiceEndpoint<UserDeviceOfflineRequest, void> {
  readonly path: string = '/v1/user/device-offline';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
