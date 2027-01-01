import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { ProtoReader } from '../../../protocol/ProtoReader';
import { decodeResponseHeader, checkResponseHeader } from '../../../protocol/ResponseHeader';
import type { ResponseHeaderData } from '../../../protocol/ResponseHeader';
import { ProtoWriter } from '../../../protocol/ProtoWriter';

export interface GroupListMemberRequest {
  size: number;
  page: number;
  groupId: string;
  memberName?: string;
}

export class GroupListMemberUser1 {
  userId: string = '';
  nickname: string = '';
  nicknameId: number = 0;
  avatarUrl: string = '';
  avatarId: number = 0;
  isVip: number = 0;
}

function readGroupListMemberUser1(bytes: Uint8Array): GroupListMemberUser1 {
  const reader = new ProtoReader(bytes);
  const value = new GroupListMemberUser1();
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

export class GroupListMemberGroupMember {
  groupId: string = '';
  user?: GroupListMemberUser1;
  userLevel: number = 0;
  gag: number = 0;
  isGagging: number = 0;
}

function readGroupListMemberGroupMember(bytes: Uint8Array): GroupListMemberGroupMember {
  const reader = new ProtoReader(bytes);
  const value = new GroupListMemberGroupMember();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      value.groupId = reader.readString();
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.user = readGroupListMemberUser1(reader.readBytes());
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

export class GroupListMemberResult {
  members: GroupListMemberGroupMember[] = [];
  membersTotal: number = 0;
}

function readGroupListMemberResult(bytes: Uint8Array): GroupListMemberResult {
  const reader = new ProtoReader(bytes);
  const value = new GroupListMemberResult();
  let header: ResponseHeaderData | undefined = undefined;
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      header = decodeResponseHeader(reader.readBytes());
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.members.push(readGroupListMemberGroupMember(reader.readBytes()));
    } else if (tag.fieldNumber === 3 && tag.wireType === 0) {
      value.membersTotal = reader.readInt64();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  checkResponseHeader(header);
  return value;
}

export class ListMember extends ProtoEndpoint<GroupListMemberRequest, GroupListMemberResult> {
  readonly path: string = '/v1/group/list-member';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: GroupListMemberRequest): Uint8Array {
    const writer = new ProtoWriter();
    const pagination = new ProtoWriter();
    pagination.writeInt32(1, request.size);
    pagination.writeInt32(2, request.page);
    writer.writeMessage(2, pagination.toBytes());
    writer.writeString(3, request.groupId);
    if (request.memberName !== undefined) {
      writer.writeString(4, request.memberName);
    }
    return writer.toBytes();
  }

  decodeProto(bytes: Uint8Array): GroupListMemberResult {
    return readGroupListMemberResult(bytes);
  }
}
