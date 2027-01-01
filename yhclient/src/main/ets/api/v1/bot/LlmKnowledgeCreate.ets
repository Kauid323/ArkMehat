import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface BotLlmKnowledgeCreateRequest {
  botId: string;
  knowledgeId: number;
}

export class LlmKnowledgeCreate extends ServiceEndpoint<BotLlmKnowledgeCreateRequest, void> {
  readonly path: string = '/v1/bot/llm/knowledge/create';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
