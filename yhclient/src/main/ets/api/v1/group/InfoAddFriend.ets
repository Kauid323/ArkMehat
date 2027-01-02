import { encode, response } from '../../../protocol/Codec';
import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupInfoAddFriendRequest {
  keyword: string;
}

export class GroupInfoAddFriendTagGroup {
  id: number = 0;
  groupId: string = '';
  tag: string = '';
  color: string = '';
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

export class GroupInfoAddFriendResult {
  data?: GroupInfoAddFriendGroup;
}

export class InfoAddFriend extends ProtoEndpoint<GroupInfoAddFriendRequest, GroupInfoAddFriendResult> {
  readonly path: string = '/v1/group/info-add-friend';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: GroupInfoAddFriendRequest): Uint8Array {
    return encode('GroupInfoAddFriendRequest', request);
  }

  decodeProto(bytes: Uint8Array): GroupInfoAddFriendResult {
    return response<GroupInfoAddFriendResult>('GroupInfoAddFriendResult', bytes, new GroupInfoAddFriendResult());
  }
}
