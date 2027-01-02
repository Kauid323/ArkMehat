import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { decodeDetail, encodeDetail } from '../../../protocol/DetailProto';

import { UserMedalMedal } from './Medal';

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

interface UserAttributes {
  lastActive: string;
  introduction: string;
}

interface UserRemark {
  text: string;
}

interface UserWire extends UserDetail {
  attr?: UserAttributes;
  note?: UserRemark;
}

export class GetUser extends ProtoEndpoint<string, UserDetail> {
  readonly path: string = '/v1/user/get-user';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(id: string): Uint8Array {
    return encodeDetail(id);
  }

  decodeProto(bytes: Uint8Array): UserDetail {
    const data = decodeDetail<UserWire>('UserDetailResponse', bytes);
    data.introduction = data.attr?.introduction ?? '';
    data.lastActive = data.attr?.lastActive ?? '';
    data.remark = data.note?.text ?? '';
    return data;
  }
}
