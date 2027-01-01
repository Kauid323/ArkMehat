import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface BotEditSubscribedLinkRequest {
  botId: string;
  link: string;
  subscribeType: number;
}

export class EditSubscribedLink extends ServiceEndpoint<BotEditSubscribedLinkRequest, void> {
  readonly path: string = '/v1/bot/edit-subscribed-link';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
