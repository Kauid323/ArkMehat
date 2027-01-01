import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { ProtoReader } from '../../../protocol/ProtoReader';
import { decodeResponseHeader, checkResponseHeader } from '../../../protocol/ResponseHeader';
import type { ResponseHeaderData } from '../../../protocol/ResponseHeader';
import { ProtoWriter } from '../../../protocol/ProtoWriter';

export interface FriendRequestListRequest {
  size: number;
  page: number;
}

export class FriendRequestListFriendRequestItem {
  recvNickname: string = '';
  recvAvatarUrl: string = '';
  senderNickname: string = '';
  senderAvatarUrl: string = '';
  groupName: string = '';
  groupAvatarUrl: string = '';
  senderId: string = '';
  userId: string = '';
  chatType: number = 0;
  typ: number = 0;
  chatId: string = '';
  recvId: string = '';
  agree: number = 0;
  agreeTime: number = 0;
  agreeReason: string = '';
  createTime: number = 0;
  createTimeText: string = '';
  requestId: number = 0;
  botName: string = '';
  botAvatarUrl: string = '';
  ignore: number = 0;
  operatorNickname: string = '';
  remark: string = '';
  isVip: number = 0;
}

function readFriendRequestListFriendRequestItem(bytes: Uint8Array): FriendRequestListFriendRequestItem {
  const reader = new ProtoReader(bytes);
  const value = new FriendRequestListFriendRequestItem();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      value.recvNickname = reader.readString();
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.recvAvatarUrl = reader.readString();
    } else if (tag.fieldNumber === 3 && tag.wireType === 2) {
      value.senderNickname = reader.readString();
    } else if (tag.fieldNumber === 4 && tag.wireType === 2) {
      value.senderAvatarUrl = reader.readString();
    } else if (tag.fieldNumber === 5 && tag.wireType === 2) {
      value.groupName = reader.readString();
    } else if (tag.fieldNumber === 6 && tag.wireType === 2) {
      value.groupAvatarUrl = reader.readString();
    } else if (tag.fieldNumber === 7 && tag.wireType === 2) {
      value.senderId = reader.readString();
    } else if (tag.fieldNumber === 8 && tag.wireType === 2) {
      value.userId = reader.readString();
    } else if (tag.fieldNumber === 9 && tag.wireType === 0) {
      value.chatType = reader.readInt32();
    } else if (tag.fieldNumber === 10 && tag.wireType === 0) {
      value.typ = reader.readInt64();
    } else if (tag.fieldNumber === 11 && tag.wireType === 2) {
      value.chatId = reader.readString();
    } else if (tag.fieldNumber === 12 && tag.wireType === 2) {
      value.recvId = reader.readString();
    } else if (tag.fieldNumber === 13 && tag.wireType === 0) {
      value.agree = reader.readInt64();
    } else if (tag.fieldNumber === 14 && tag.wireType === 0) {
      value.agreeTime = reader.readInt64();
    } else if (tag.fieldNumber === 15 && tag.wireType === 2) {
      value.agreeReason = reader.readString();
    } else if (tag.fieldNumber === 16 && tag.wireType === 0) {
      value.createTime = reader.readInt64();
    } else if (tag.fieldNumber === 17 && tag.wireType === 2) {
      value.createTimeText = reader.readString();
    } else if (tag.fieldNumber === 18 && tag.wireType === 0) {
      value.requestId = reader.readInt64();
    } else if (tag.fieldNumber === 19 && tag.wireType === 2) {
      value.botName = reader.readString();
    } else if (tag.fieldNumber === 20 && tag.wireType === 2) {
      value.botAvatarUrl = reader.readString();
    } else if (tag.fieldNumber === 21 && tag.wireType === 0) {
      value.ignore = reader.readInt64();
    } else if (tag.fieldNumber === 22 && tag.wireType === 2) {
      value.operatorNickname = reader.readString();
    } else if (tag.fieldNumber === 23 && tag.wireType === 2) {
      value.remark = reader.readString();
    } else if (tag.fieldNumber === 24 && tag.wireType === 0) {
      value.isVip = reader.readInt64();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return value;
}

export class FriendRequestListResult {
  friendRequests: FriendRequestListFriendRequestItem[] = [];
  total: number = 0;
  nothandleTotal: number = 0;
}

function readFriendRequestListResult(bytes: Uint8Array): FriendRequestListResult {
  const reader = new ProtoReader(bytes);
  const value = new FriendRequestListResult();
  let header: ResponseHeaderData | undefined = undefined;
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      header = decodeResponseHeader(reader.readBytes());
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.friendRequests.push(readFriendRequestListFriendRequestItem(reader.readBytes()));
    } else if (tag.fieldNumber === 3 && tag.wireType === 0) {
      value.total = reader.readInt64();
    } else if (tag.fieldNumber === 4 && tag.wireType === 0) {
      value.nothandleTotal = reader.readInt64();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  checkResponseHeader(header);
  return value;
}

export class RequestList extends ProtoEndpoint<FriendRequestListRequest, FriendRequestListResult> {
  readonly path: string = '/v1/friend/request-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: FriendRequestListRequest): Uint8Array {
    const writer = new ProtoWriter();
    const pagination = new ProtoWriter();
    pagination.writeInt32(1, request.size);
    pagination.writeInt32(2, request.page);
    writer.writeMessage(1, pagination.toBytes());
    return writer.toBytes();
  }

  decodeProto(bytes: Uint8Array): FriendRequestListResult {
    return readFriendRequestListResult(bytes);
  }
}
