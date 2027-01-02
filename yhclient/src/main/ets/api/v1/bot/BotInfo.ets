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
    return decodeDetail<BotDetail>('BotDetailResponse', bytes);
  }
}
