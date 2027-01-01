import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface BotLlmCleanContentRequest {
  botId: string;
}

export class LlmCleanContent extends ServiceEndpoint<BotLlmCleanContentRequest, void> {
  readonly path: string = '/v1/bot/llm/clean-content';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
