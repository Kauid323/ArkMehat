import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface BotLlmLlmSettingRefParamsRequest {
  chatId: string;
  chatType: number;
}

export interface BotLlmLlmSettingRefParamsResult {
  list?: Object[];
}

export class LlmLlmSettingRefParams extends DataEndpoint<BotLlmLlmSettingRefParamsRequest, BotLlmLlmSettingRefParamsResult> {
  readonly path: string = '/v1/bot/llm/llm-setting-ref-params';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
