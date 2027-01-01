import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface BotResetBotTokenRequest {
  botId: string;
}

export interface BotResetBotTokenResult {
  token?: string;
}

export class ResetBotToken extends DataEndpoint<BotResetBotTokenRequest, BotResetBotTokenResult> {
  readonly path: string = '/v1/bot/reset-bot-token';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
