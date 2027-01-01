import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface BotWebEditBotRequest {
  nickname: string;
  introduction: string;
  avatarUrl: string;
  botId: string;
  private: number;
}

export class WebEditBot extends ServiceEndpoint<BotWebEditBotRequest, void> {
  readonly path: string = '/v1/bot/web-edit-bot';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
