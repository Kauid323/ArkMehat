import { encode, response } from '../../../protocol/Codec';
import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface FriendRequestListRequest {
  size: number;
  page: number;
}

interface WireRequest {
  pagination: FriendRequestListRequest;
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

export class FriendRequestListResult {
  friendRequests: FriendRequestListFriendRequestItem[] = [];
  total: number = 0;
  nothandleTotal: number = 0;
}

export class RequestList extends ProtoEndpoint<FriendRequestListRequest, FriendRequestListResult> {
  readonly path: string = '/v1/friend/request-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: FriendRequestListRequest): Uint8Array {
    const body: WireRequest = {
      pagination: request
    };
    return encode('FriendRequestListRequest', body);
  }

  decodeProto(bytes: Uint8Array): FriendRequestListResult {
    return response<FriendRequestListResult>('FriendRequestListResult', bytes, new FriendRequestListResult());
  }
}
