import { encode } from '../../../protocol/Codec';
import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { decodeThinResponse } from '../../../protocol/msg/RecallMessageProto';

export interface UserEditAvatarRequest {
  avatarUrl: string;
}

export class EditAvatar extends ProtoEndpoint<UserEditAvatarRequest, void> {
  readonly path: string = '/v1/user/edit-avatar';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: UserEditAvatarRequest): Uint8Array {
    return encode('UserEditAvatarRequest', request);
  }

  decodeProto(bytes: Uint8Array): void {
    decodeThinResponse(bytes);
  }
}
