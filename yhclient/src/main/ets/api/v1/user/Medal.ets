import { response } from '../../../protocol/Codec';
import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export class UserMedalMedal {
  id: number = 0;
  name: string = '';
  desc: string = '';
  imageUrl: string = '';
  sort: number = 0;
}

export class UserMedalResult {
  medal: UserMedalMedal[] = [];
}

export class Medal extends ProtoEndpoint<void, UserMedalResult> {
  readonly path: string = '/v1/user/medal';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(): Uint8Array {
    return new Uint8Array(0);
  }

  decodeProto(bytes: Uint8Array): UserMedalResult {
    return response<UserMedalResult>('UserMedalResult', bytes, new UserMedalResult());
  }
}
