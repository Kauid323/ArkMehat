import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { ProtoReader } from '../../../protocol/ProtoReader';
import { decodeResponseHeader, checkResponseHeader } from '../../../protocol/ResponseHeader';
import type { ResponseHeaderData } from '../../../protocol/ResponseHeader';
import { ProtoWriter } from '../../../protocol/ProtoWriter';

export interface GroupCreateGroupRequest {
  name: string;
  introduction: string;
  avatarUrl: string;
}

export class GroupCreateGroupResult {
  groupId: string = '';
}

function readGroupCreateGroupResult(bytes: Uint8Array): GroupCreateGroupResult {
  const reader = new ProtoReader(bytes);
  const value = new GroupCreateGroupResult();
  let header: ResponseHeaderData | undefined = undefined;
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      header = decodeResponseHeader(reader.readBytes());
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.groupId = reader.readString();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  checkResponseHeader(header);
  return value;
}

export class CreateGroup extends ProtoEndpoint<GroupCreateGroupRequest, GroupCreateGroupResult> {
  readonly path: string = '/v1/group/create-group';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: GroupCreateGroupRequest): Uint8Array {
    const writer = new ProtoWriter();
    writer.writeString(2, request.name);
    writer.writeString(3, request.introduction);
    writer.writeString(4, request.avatarUrl);
    return writer.toBytes();
  }

  decodeProto(bytes: Uint8Array): GroupCreateGroupResult {
    return readGroupCreateGroupResult(bytes);
  }
}
