import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { ProtoReader } from '../../../protocol/ProtoReader';
import { decodeResponseHeader, checkResponseHeader } from '../../../protocol/ResponseHeader';
import type { ResponseHeaderData } from '../../../protocol/ResponseHeader';
import { ProtoWriter } from '../../../protocol/ProtoWriter';

export interface GroupInfoAddFriendRequest {
  keyword: string;
}

export class GroupInfoAddFriendTagGroup {
  id: number = 0;
  groupId: string = '';
  tag: string = '';
  color: string = '';
}

function readGroupInfoAddFriendTagGroup(bytes: Uint8Array): GroupInfoAddFriendTagGroup {
  const reader = new ProtoReader(bytes);
  const value = new GroupInfoAddFriendTagGroup();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 0) {
      value.id = reader.readInt64();
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.groupId = reader.readString();
    } else if (tag.fieldNumber === 3 && tag.wireType === 2) {
      value.tag = reader.readString();
    } else if (tag.fieldNumber === 4 && tag.wireType === 2) {
      value.color = reader.readString();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return value;
}

export class GroupInfoAddFriendGroup {
  groupId: string = '';
  name: string = '';
  avatarUrl: string = '';
  avatarId: number = 0;
  introduction: string = '';
  headcount: number = 0;
  createBy: string = '';
  alwaysAgree: number = 0;
  myLevel: number = 0;
  readHistory: number = 0;
  category: string = '';
  categoryId: number = 0;
  private: number = 0;
  noNotify: number = 0;
  baId: number = 0;
  baName: string = '';
  banId: number = 0;
  banEndTime: number = 0;
  isSticky: number = 0;
  admins: string[] = [];
  gag: number = 0;
  msgTypeLimit: string = '';
  masterId: string = '';
  isRecommend: number = 0;
  isGagging: number = 0;
  tags: string[] = [];
  tagGroups: GroupInfoAddFriendTagGroup[] = [];
  myGroupNickname: string = '';
  keyword: string = '';
  hideMember: number = 0;
  blockFriends: number = 0;
  autoDeleteMessage: number = 0;
  stopMemberUploadGroupFile: number = 0;
  banReason: string = '';
}

function readGroupInfoAddFriendGroup(bytes: Uint8Array): GroupInfoAddFriendGroup {
  const reader = new ProtoReader(bytes);
  const value = new GroupInfoAddFriendGroup();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      value.groupId = reader.readString();
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.name = reader.readString();
    } else if (tag.fieldNumber === 3 && tag.wireType === 2) {
      value.avatarUrl = reader.readString();
    } else if (tag.fieldNumber === 4 && tag.wireType === 0) {
      value.avatarId = reader.readInt64();
    } else if (tag.fieldNumber === 5 && tag.wireType === 2) {
      value.introduction = reader.readString();
    } else if (tag.fieldNumber === 6 && tag.wireType === 0) {
      value.headcount = reader.readInt64();
    } else if (tag.fieldNumber === 7 && tag.wireType === 2) {
      value.createBy = reader.readString();
    } else if (tag.fieldNumber === 8 && tag.wireType === 0) {
      value.alwaysAgree = reader.readInt64();
    } else if (tag.fieldNumber === 9 && tag.wireType === 0) {
      value.myLevel = reader.readInt64();
    } else if (tag.fieldNumber === 10 && tag.wireType === 0) {
      value.readHistory = reader.readInt64();
    } else if (tag.fieldNumber === 11 && tag.wireType === 2) {
      value.category = reader.readString();
    } else if (tag.fieldNumber === 12 && tag.wireType === 0) {
      value.categoryId = reader.readInt64();
    } else if (tag.fieldNumber === 13 && tag.wireType === 0) {
      value.private = reader.readInt32();
    } else if (tag.fieldNumber === 14 && tag.wireType === 0) {
      value.noNotify = reader.readInt32();
    } else if (tag.fieldNumber === 15 && tag.wireType === 0) {
      value.baId = reader.readInt64();
    } else if (tag.fieldNumber === 16 && tag.wireType === 2) {
      value.baName = reader.readString();
    } else if (tag.fieldNumber === 17 && tag.wireType === 0) {
      value.banId = reader.readInt64();
    } else if (tag.fieldNumber === 18 && tag.wireType === 0) {
      value.banEndTime = reader.readInt64();
    } else if (tag.fieldNumber === 19 && tag.wireType === 0) {
      value.isSticky = reader.readInt64();
    } else if (tag.fieldNumber === 20 && tag.wireType === 2) {
      value.admins.push(reader.readString());
    } else if (tag.fieldNumber === 21 && tag.wireType === 0) {
      value.gag = reader.readInt64();
    } else if (tag.fieldNumber === 22 && tag.wireType === 2) {
      value.msgTypeLimit = reader.readString();
    } else if (tag.fieldNumber === 23 && tag.wireType === 2) {
      value.masterId = reader.readString();
    } else if (tag.fieldNumber === 24 && tag.wireType === 0) {
      value.isRecommend = reader.readInt64();
    } else if (tag.fieldNumber === 25 && tag.wireType === 0) {
      value.isGagging = reader.readInt64();
    } else if (tag.fieldNumber === 26 && tag.wireType === 2) {
      value.tags.push(reader.readString());
    } else if (tag.fieldNumber === 27 && tag.wireType === 2) {
      value.tagGroups.push(readGroupInfoAddFriendTagGroup(reader.readBytes()));
    } else if (tag.fieldNumber === 28 && tag.wireType === 2) {
      value.myGroupNickname = reader.readString();
    } else if (tag.fieldNumber === 29 && tag.wireType === 2) {
      value.keyword = reader.readString();
    } else if (tag.fieldNumber === 30 && tag.wireType === 0) {
      value.hideMember = reader.readInt64();
    } else if (tag.fieldNumber === 31 && tag.wireType === 0) {
      value.blockFriends = reader.readInt64();
    } else if (tag.fieldNumber === 32 && tag.wireType === 0) {
      value.autoDeleteMessage = reader.readInt64();
    } else if (tag.fieldNumber === 33 && tag.wireType === 0) {
      value.stopMemberUploadGroupFile = reader.readInt64();
    } else if (tag.fieldNumber === 34 && tag.wireType === 2) {
      value.banReason = reader.readString();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return value;
}

export class GroupInfoAddFriendResult {
  data?: GroupInfoAddFriendGroup;
}

function readGroupInfoAddFriendResult(bytes: Uint8Array): GroupInfoAddFriendResult {
  const reader = new ProtoReader(bytes);
  const value = new GroupInfoAddFriendResult();
  let header: ResponseHeaderData | undefined = undefined;
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      header = decodeResponseHeader(reader.readBytes());
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.data = readGroupInfoAddFriendGroup(reader.readBytes());
    } else {
      reader.skipField(tag.wireType);
    }
  }
  checkResponseHeader(header);
  return value;
}

export class InfoAddFriend extends ProtoEndpoint<GroupInfoAddFriendRequest, GroupInfoAddFriendResult> {
  readonly path: string = '/v1/group/info-add-friend';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: GroupInfoAddFriendRequest): Uint8Array {
    const writer = new ProtoWriter();
    writer.writeString(2, request.keyword);
    return writer.toBytes();
  }

  decodeProto(bytes: Uint8Array): GroupInfoAddFriendResult {
    return readGroupInfoAddFriendResult(bytes);
  }
}
