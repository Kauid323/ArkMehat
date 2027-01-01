import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface BotLlmKnowledgeListRequest {
  botId: string;
}

export interface BotLlmKnowledgeListResultListItem {
  id?: number;
  botId?: string;
  botLlmId?: number;
  name?: string;
  url?: string;
  status?: number;
  isStop?: number;
  charLength?: number;
  paragraphCount?: number;
  createBy?: string;
  createTime?: number;
  updateBy?: string;
  updateTime?: number;
  delFlag?: number;
}

export interface BotLlmKnowledgeListResult {
  list?: Array<BotLlmKnowledgeListResultListItem>;
}

export class LlmKnowledgeList extends DataEndpoint<BotLlmKnowledgeListRequest, BotLlmKnowledgeListResult> {
  readonly path: string = '/v1/bot/llm/knowledge/list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
