import { encode, response } from '../../../protocol/Codec';
import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupListMemberRequest {
  size: number;
  page: number;
  groupId: string;
  memberName?: string;
}

interface WireRequest {
  pagination: GroupListMemberRequest;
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

export class GroupListMemberGroupMember {
  groupId: string = '';
  user?: GroupListMemberUser1;
  userLevel: number = 0;
  gag: number = 0;
  isGagging: number = 0;
}

export class GroupListMemberResult {
  members: GroupListMemberGroupMember[] = [];
  membersTotal: number = 0;
}

export class ListMember extends ProtoEndpoint<GroupListMemberRequest, GroupListMemberResult> {
  readonly path: string = '/v1/group/list-member';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: GroupListMemberRequest): Uint8Array {
    const body: WireRequest = {
      pagination: request,
      groupId: request.groupId,
      memberName: request.memberName
    };
    return encode('GroupListMemberRequest', body);
  }

  decodeProto(bytes: Uint8Array): GroupListMemberResult {
    return response<GroupListMemberResult>('GroupListMemberResult', bytes, new GroupListMemberResult());
  }
}
