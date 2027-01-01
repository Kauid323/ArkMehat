import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { decodeThinResponse } from '../../../protocol/msg/RecallMessageProto';
import { ProtoWriter } from '../../../protocol/ProtoWriter';

export interface UserEditAvatarRequest {
  avatarUrl: string;
}

export class EditAvatar extends ProtoEndpoint<UserEditAvatarRequest, void> {
  readonly path: string = '/v1/user/edit-avatar';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: UserEditAvatarRequest): Uint8Array {
    const writer = new ProtoWriter();
    writer.writeString(2, request.avatarUrl);
    return writer.toBytes();
  }

  decodeProto(bytes: Uint8Array): void {
    decodeThinResponse(bytes);
  }
}
