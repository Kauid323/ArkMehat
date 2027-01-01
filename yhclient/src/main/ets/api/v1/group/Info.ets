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

export class Info extends ProtoEndpoint<string, GroupDetail> {
  readonly path: string = '/v1/group/info';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(id: string): Uint8Array {
    return encodeDetail(id);
  }

  decodeProto(bytes: Uint8Array): GroupDetail {
    const data = decodeDetail(bytes);
    return {
      id: data.text(1), name: data.text(2), avatarUrl: data.text(3), introduction: data.text(5),
      members: data.numberAt(6), ownerId: data.text(23) || data.text(7),
      category: data.text(11), nickname: data.text(28),
      alwaysAgree: data.numberAt(8),
      level: data.numberAt(9),
      readHistory: data.numberAt(10),
      categoryId: data.numberAt(12),
      private: data.numberAt(13),
      msgTypeLimit: data.text(22),
      recommended: data.numberAt(24),
      keyword: data.text(29),
      hideMember: data.numberAt(30),
      blockFriends: data.numberAt(31),
      autoDeleteMessage: data.numberAt(32),
      stopMemberUploadGroupFile: data.numberAt(33)
    };
  }
}
