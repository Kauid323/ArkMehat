import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { decodeDetail, encodeDetail } from '../../../protocol/DetailProto';

export interface GroupDetail {
  id: string;
  name: string;
  avatarUrl: string;
  introduction: string;
  members: number;
  ownerId: string;
  category: string;
  nickname: string;
  alwaysAgree: number;
  level: number;
  readHistory: number;
  categoryId: number;
  private: number;
  msgTypeLimit: string;
  recommended: number;
  keyword: string;
  hideMember: number;
  blockFriends: number;
  autoDeleteMessage: number;
  stopMemberUploadGroupFile: number;
}

interface GroupWire extends GroupDetail {
  creator: string;
}

export class Info extends ProtoEndpoint<string, GroupDetail> {
  readonly path: string = '/v1/group/info';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(id: string): Uint8Array {
    return encodeDetail(id);
  }

  decodeProto(bytes: Uint8Array): GroupDetail {
    const data = decodeDetail<GroupWire>('GroupDetailResponse', bytes);
    data.ownerId = data.ownerId || data.creator;
    return data;
  }
}
