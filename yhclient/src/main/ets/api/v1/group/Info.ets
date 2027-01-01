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
      category: data.text(11), nickname: data.text(28)
    };
  }
}
