import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface BotNewListResultBotsItem {
  chatId?: string;
  chatType?: string;
  headcount?: string;
  nickname?: string;
  introduction?: string;
  instructions?: string;
  avatarUrl?: string;
}

export interface BotNewListResult {
  bots?: Array<BotNewListResultBotsItem>;
}

export class NewList extends DataEndpoint<void, BotNewListResult> {
  readonly path: string = '/v1/bot/new-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
