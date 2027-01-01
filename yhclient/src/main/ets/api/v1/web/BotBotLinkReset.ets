import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { RequestTarget } from '../../../network/RequestContext';

export interface WebBotBotLinkResetRequest {
  botId: string;
}

export class BotBotLinkReset extends ServiceEndpoint<WebBotBotLinkResetRequest, void> {
  readonly path: string = '/v1/bot/bot-link-reset';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
  readonly target: RequestTarget = RequestTarget.Web;
}
