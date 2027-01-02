import { response } from '../../../protocol/Codec';
import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export class UserClientsClientsInfo {
  userId: string = '';
  platform: string = '';
  deviceId: string = '';
  loginTimestamp: number = 0;
}

export class UserClientsResult {
  devices: UserClientsClientsInfo[] = [];
}

export class Clients extends ProtoEndpoint<void, UserClientsResult> {
  readonly path: string = '/v1/user/clients';
  readonly method: HttpMethod = HttpMethod.GET;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(): Uint8Array {
    return new Uint8Array(0);
  }

  decodeProto(bytes: Uint8Array): UserClientsResult {
    return response<UserClientsResult>('UserClientsResult', bytes, new UserClientsResult());
  }
}
