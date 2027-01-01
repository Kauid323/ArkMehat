import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { decodeDetail, encodeDetail } from '../../../protocol/DetailProto';

import { readUserMedalMedal, UserMedalMedal } from './Medal';

export interface UserDetail {
  id: string;
  name: string;
  avatarUrl: string;
  introduction: string;
  medals: UserMedalMedal[];
  registered: string;
  onlineDays: number;
  streak: number;
  remark: string;
  lastActive: string;
}

export class GetUser extends ProtoEndpoint<string, UserDetail> {
  readonly path: string = '/v1/user/get-user';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(id: string): Uint8Array {
    return encodeDetail(id);
  }

  decodeProto(bytes: Uint8Array): UserDetail {
    const data = decodeDetail(bytes);
    const attr = data.child(19);
    return {
      id: data.text(1), name: data.text(2), avatarUrl: data.text(4), introduction: attr.text(2),
      medals: data.repeated(6).map((bytes: Uint8Array) => readUserMedalMedal(bytes)),
      registered: data.text(7), onlineDays: data.numberAt(11), streak: data.numberAt(12),
      remark: data.child(18).text(1), lastActive: attr.text(1)
    };
  }
}
