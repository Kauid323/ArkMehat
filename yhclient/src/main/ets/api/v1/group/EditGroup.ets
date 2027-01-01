import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { decodeThinResponse } from '../../../protocol/msg/RecallMessageProto';
import { ProtoWriter } from '../../../protocol/ProtoWriter';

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
    const writer = new ProtoWriter();
    writer.writeString(2, request.chatId);
    writer.writeString(3, request.name);
    writer.writeString(4, request.introduction);
    writer.writeString(5, request.avatarUrl);
    writer.writeInt64(6, request.alwaysAgree);
    writer.writeInt64(7, request.readHistory);
    writer.writeString(8, request.category);
    writer.writeInt64(9, request.categoryId);
    writer.writeInt32(10, request.private);
    writer.writeInt64(11, request.hideMember);
    writer.writeInt64(12, request.blockFriends);
    return writer.toBytes();
  }

  decodeProto(bytes: Uint8Array): void {
    decodeThinResponse(bytes);
  }
}
