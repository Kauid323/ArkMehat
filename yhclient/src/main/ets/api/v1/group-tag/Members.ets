import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { ProtoReader } from '../../../protocol/ProtoReader';
import { decodeResponseHeader, checkResponseHeader } from '../../../protocol/ResponseHeader';
import type { ResponseHeaderData } from '../../../protocol/ResponseHeader';
import { ProtoWriter } from '../../../protocol/ProtoWriter';

export interface GroupTagMembersRequest {
  size: number;
  page: number;
  groupId: string;
  tagId: number;
}

export class GroupTagMembersUser1 {
  userId: string = '';
  nickname: string = '';
  nicknameId: number = 0;
  avatarUrl: string = '';
  avatarId: number = 0;
  isVip: number = 0;
}

function readGroupTagMembersUser1(bytes: Uint8Array): GroupTagMembersUser1 {
  const reader = new ProtoReader(bytes);
  const value = new GroupTagMembersUser1();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      value.userId = reader.readString();
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.nickname = reader.readString();
    } else if (tag.fieldNumber === 3 && tag.wireType === 0) {
      value.nicknameId = reader.readInt64();
    } else if (tag.fieldNumber === 4 && tag.wireType === 2) {
      value.avatarUrl = reader.readString();
    } else if (tag.fieldNumber === 5 && tag.wireType === 0) {
      value.avatarId = reader.readInt64();
    } else if (tag.fieldNumber === 6 && tag.wireType === 0) {
      value.isVip = reader.readInt64();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return value;
}

export class GroupTagMembersGroupMember {
  groupId: string = '';
  user?: GroupTagMembersUser1;
  userLevel: number = 0;
  gag: number = 0;
  isGagging: number = 0;
}

function readGroupTagMembersGroupMember(bytes: Uint8Array): GroupTagMembersGroupMember {
  const reader = new ProtoReader(bytes);
  const value = new GroupTagMembersGroupMember();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      value.groupId = reader.readString();
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.user = readGroupTagMembersUser1(reader.readBytes());
    } else if (tag.fieldNumber === 3 && tag.wireType === 0) {
      value.userLevel = reader.readInt32();
    } else if (tag.fieldNumber === 4 && tag.wireType === 0) {
      value.gag = reader.readInt64();
    } else if (tag.fieldNumber === 5 && tag.wireType === 0) {
      value.isGagging = reader.readInt64();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return value;
}

export class GroupTagMembersResult {
  members: GroupTagMembersGroupMember[] = [];
  membersTotal: number = 0;
}

function readGroupTagMembersResult(bytes: Uint8Array): GroupTagMembersResult {
  const reader = new ProtoReader(bytes);
  const value = new GroupTagMembersResult();
  let header: ResponseHeaderData | undefined = undefined;
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      header = decodeResponseHeader(reader.readBytes());
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.members.push(readGroupTagMembersGroupMember(reader.readBytes()));
    } else if (tag.fieldNumber === 3 && tag.wireType === 0) {
      value.membersTotal = reader.readInt64();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  checkResponseHeader(header);
  return value;
}

export class Members extends ProtoEndpoint<GroupTagMembersRequest, GroupTagMembersResult> {
  readonly path: string = '/v1/group-tag/members';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: GroupTagMembersRequest): Uint8Array {
    const writer = new ProtoWriter();
    const pagination = new ProtoWriter();
    pagination.writeInt32(1, request.size);
    pagination.writeInt32(2, request.page);
    writer.writeMessage(2, pagination.toBytes());
    writer.writeString(3, request.groupId);
    writer.writeInt64(4, request.tagId);
    return writer.toBytes();
  }

  decodeProto(bytes: Uint8Array): GroupTagMembersResult {
    return readGroupTagMembersResult(bytes);
  }
}
