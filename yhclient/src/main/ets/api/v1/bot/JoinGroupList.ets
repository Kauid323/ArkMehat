import { encode, response } from '../../../protocol/Codec';
import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface BotJoinGroupListRequest {
  size: number;
  page: number;
  botId: string;
  keywords?: string;
}

interface WireRequest {
  pagination: BotJoinGroupListRequest;
  botId: string;
  keywords?: string;
}

export class BotJoinGroupListGroup {
  id: string = '';
  name: string = '';
  avatarUrl: string = '';
}

export class BotJoinGroupListResult {
  group: BotJoinGroupListGroup[] = [];
  total: number = 0;
}

export class JoinGroupList extends ProtoEndpoint<BotJoinGroupListRequest, BotJoinGroupListResult> {
  readonly path: string = '/v1/bot/join-group-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: BotJoinGroupListRequest): Uint8Array {
    const body: WireRequest = {
      pagination: request,
      botId: request.botId,
      keywords: request.keywords
    };
    return encode('BotJoinGroupListRequest', body);
  }

  decodeProto(bytes: Uint8Array): BotJoinGroupListResult {
    return response<BotJoinGroupListResult>('BotJoinGroupListResult', bytes, new BotJoinGroupListResult());
  }
}
