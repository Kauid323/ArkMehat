import { encode, response } from '../../../protocol/Codec';
import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface BotFollowerListRequest {
  size: number;
  page: number;
  botId: string;
  keywords?: string;
}

interface WireRequest {
  pagination: BotFollowerListRequest;
  botId: string;
  keywords?: string;
}

export class BotFollowerListUser {
  userId: string = '';
  name: string = '';
  avatarUrl: string = '';
  isVip: boolean = false;
}

export class BotFollowerListResult {
  user: BotFollowerListUser[] = [];
  total: number = 0;
}

export class FollowerList extends ProtoEndpoint<BotFollowerListRequest, BotFollowerListResult> {
  readonly path: string = '/v1/bot/follower-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: BotFollowerListRequest): Uint8Array {
    const body: WireRequest = {
      pagination: request,
      botId: request.botId,
      keywords: request.keywords
    };
    return encode('BotFollowerListRequest', body);
  }

  decodeProto(bytes: Uint8Array): BotFollowerListResult {
    return response<BotFollowerListResult>('BotFollowerListResult', bytes, new BotFollowerListResult());
  }
}
