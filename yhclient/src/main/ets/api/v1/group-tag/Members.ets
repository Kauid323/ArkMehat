import { encode, response } from '../../../protocol/Codec';
import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupTagMembersRequest {
  size: number;
  page: number;
  groupId: string;
  tagId: number;
}

interface WireRequest {
  pagination: GroupTagMembersRequest;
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

export class GroupTagMembersGroupMember {
  groupId: string = '';
  user?: GroupTagMembersUser1;
  userLevel: number = 0;
  gag: number = 0;
  isGagging: number = 0;
}

export class GroupTagMembersResult {
  members: GroupTagMembersGroupMember[] = [];
  membersTotal: number = 0;
}

export class Members extends ProtoEndpoint<GroupTagMembersRequest, GroupTagMembersResult> {
  readonly path: string = '/v1/group-tag/members';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: GroupTagMembersRequest): Uint8Array {
    const body: WireRequest = {
      pagination: request,
      groupId: request.groupId,
      tagId: request.tagId
    };
    return encode('GroupTagMembersRequest', body);
  }

  decodeProto(bytes: Uint8Array): GroupTagMembersResult {
    return response<GroupTagMembersResult>('GroupTagMembersResult', bytes, new GroupTagMembersResult());
  }
}
