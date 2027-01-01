import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { encodeUtf8 } from '../../../protocol/Utf8';

export interface UserLogoutRequest {
  deviceId: string;
}

export class Logout extends ServiceEndpoint<UserLogoutRequest, void> {
  readonly path: string = '/v1/user/logout';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  requestBody(request: UserLogoutRequest): Uint8Array {
    return encodeUtf8(JSON.stringify({ 'device-id': request.deviceId } as Record<string, string>));
  }
}
