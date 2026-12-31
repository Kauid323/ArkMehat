import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { decodeUserInfoResponse } from '../../../protocol/user/UserInfoProto';

export interface UserInfo {
  userId: string;
  nickname: string;
  avatarUrl: string;
  phone: string;
  email: string;
  isVip: boolean;
}

export class Info extends ProtoEndpoint<void, UserInfo> {
  readonly path: string = '/v1/user/info';
  readonly method: HttpMethod = HttpMethod.GET;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(): Uint8Array {
    return new Uint8Array(0);
  }

  decodeProto(bytes: Uint8Array): UserInfo {
    const user = decodeUserInfoResponse(bytes);
    return {
      userId: user.userId,
      nickname: user.nickname,
      avatarUrl: user.avatarUrl,
      phone: user.phone,
      email: user.email,
      isVip: user.vip === 1
    };
  }
}
