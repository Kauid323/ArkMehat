import { encode, response } from '../../../protocol/Codec';
import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface BotBoardRequest {
  id: string;
  chatType: number;
}

export class BotBoardBotBoardMessage {
  botId: string = '';
  chatId: string = '';
  chatType: number = 0;
  content: string = '';
  contentType: number = 0;
  sendTime: number = 0;
  botNickname: string = '';
}

export class BotBoardResult {
  data?: BotBoardBotBoardMessage;
}

export class Board extends ProtoEndpoint<BotBoardRequest, BotBoardResult> {
  readonly path: string = '/v1/bot/board';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: BotBoardRequest): Uint8Array {
    return encode('BotBoardRequest', request);
  }

  decodeProto(bytes: Uint8Array): BotBoardResult {
    return response<BotBoardResult>('BotBoardResult', bytes, new BotBoardResult());
  }
}
