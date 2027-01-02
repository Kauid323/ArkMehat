import { encode } from '../../../protocol/Codec';
import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { decodeThinResponse } from '../../../protocol/msg/RecallMessageProto';

export interface UserEditNicknameRequest {
  nickname: string;
}

export class EditNickname extends ProtoEndpoint<UserEditNicknameRequest, void> {
  readonly path: string = '/v1/user/edit-nickname';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: UserEditNicknameRequest): Uint8Array {
    return encode('UserEditNicknameRequest', request);
  }

  decodeProto(bytes: Uint8Array): void {
    decodeThinResponse(bytes);
  }
}
