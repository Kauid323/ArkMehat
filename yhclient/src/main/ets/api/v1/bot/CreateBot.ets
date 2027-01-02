import { encode, response } from '../../../protocol/Codec';
import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface BotCreateBotRequest {
  name: string;
  introduction: string;
  avatarUrl: string;
  private: boolean;
}

export class BotCreateBotBot {
  botId: string = '';
  botName: string = '';
  botNameId: number = 0;
  botAvatar: string = '';
  botAvatarId: number = 0;
  botDescription: string = '';
  createBy: string = '';
  createTime: number = 0;
  headcount: number = 0;
  private: number = 0;
  isStop: number = 0;
  settingJson: string = '';
  alwaysAgree: number = 0;
  type: number = 0;
  noNotify: number = 0;
  banId: number = 0;
  banEndTime: number = 0;
  isSticky: number = 0;
  delFlag: number = 0;
  groupLimit: number = 0;
  isBigModel: number = 0;
  banReason: string = '';
}

export class BotCreateBotResult {
  data?: BotCreateBotBot;
}

export class CreateBot extends ProtoEndpoint<BotCreateBotRequest, BotCreateBotResult> {
  readonly path: string = '/v1/bot/create-bot';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: BotCreateBotRequest): Uint8Array {
    return encode('BotCreateBotRequest', request);
  }

  decodeProto(bytes: Uint8Array): BotCreateBotResult {
    return response<BotCreateBotResult>('BotCreateBotResult', bytes, new BotCreateBotResult());
  }
}
