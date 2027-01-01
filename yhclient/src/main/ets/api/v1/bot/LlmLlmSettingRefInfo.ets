import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface BotLlmLlmSettingRefInfoRequest {
  botId: string;
}

export interface BotLlmLlmSettingRefInfoResult {
  historyCount?: number;
  id?: number;
  isBigModel?: number;
  isNeedReply?: number;
  key?: string;
  llmBaseUrl?: string;
  llmId?: number;
  llmModelName?: string;
  llmName?: string;
  mcpJson?: string;
  paramJson?: string;
  prompt?: string;
}

export class LlmLlmSettingRefInfo extends DataEndpoint<BotLlmLlmSettingRefInfoRequest, BotLlmLlmSettingRefInfoResult> {
  readonly path: string = '/v1/bot/llm/llm-setting-ref-info';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
