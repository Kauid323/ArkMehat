import { encode } from '../../../protocol/Codec';
import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { decodeThinResponse } from '../../../protocol/msg/RecallMessageProto';

export interface GroupEditGroupRequest {
  chatId: string;
  name: string;
  introduction: string;
  avatarUrl: string;
  alwaysAgree: number;
  readHistory: number;
  category: string;
  categoryId: number;
  private: number;
  hideMember: number;
  blockFriends: number;
}

export class EditGroup extends ProtoEndpoint<GroupEditGroupRequest, void> {
  readonly path: string = '/v1/group/edit-group';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: GroupEditGroupRequest): Uint8Array {
    return encode('GroupEditGroupRequest', request);
  }

  decodeProto(bytes: Uint8Array): void {
    decodeThinResponse(bytes);
  }
}
