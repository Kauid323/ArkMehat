import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { decodeDetail, encodeDetail } from '../../../protocol/DetailProto';

export interface BotDetail {
  id: string;
  name: string;
  avatarUrl: string;
  introduction: string;
  users: number;
  creatorId: string;
  stopped: boolean;
}

export class BotInfo extends ProtoEndpoint<string, BotDetail> {
  readonly path: string = '/v1/bot/bot-info';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(id: string): Uint8Array {
    return encodeDetail(id);
  }

  decodeProto(bytes: Uint8Array): BotDetail {
    const data = decodeDetail(bytes);
    return {
      id: data.text(1), name: data.text(2), avatarUrl: data.text(4), introduction: data.text(6),
      users: data.numberAt(9), creatorId: data.text(7), stopped: data.numberAt(11) !== 0
    };
  }
}
