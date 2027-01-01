import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface BotLlmLlmSettingListResultListItemSubItemsItem {
  icon?: Object | null;
  id?: number;
  name?: string;
  params?: string;
  parent_id?: number;
  subItems?: Object | null;
  tag?: string;
}

export interface BotLlmLlmSettingListResultListItem {
  icon?: string;
  id?: number;
  name?: string;
  params?: string;
  parent_id?: number;
  subItems?: Array<BotLlmLlmSettingListResultListItemSubItemsItem>;
  tag?: string;
}

export interface BotLlmLlmSettingListResult {
  list?: Array<BotLlmLlmSettingListResultListItem>;
  msg?: string;
}

export class LlmLlmSettingList extends DataEndpoint<void, BotLlmLlmSettingListResult> {
  readonly path: string = '/v1/bot/llm/llm-setting-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
