import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface BotConsoleMyBotsResultListBotsItem {
  botId?: string;
  nickname?: string;
  avatarUrl?: string;
  token?: string;
  link?: string;
  linkStop?: string;
  subscribeType?: string;
  settingJson?: string;
  introduction?: string;
}

export interface BotConsoleMyBotsResultList {
  bots?: Array<BotConsoleMyBotsResultListBotsItem>;
}

export interface BotConsoleMyBotsResult {
  botsTotal?: number;
  list?: BotConsoleMyBotsResultList;
}

export class ConsoleMyBots extends DataEndpoint<void, BotConsoleMyBotsResult> {
  readonly path: string = '/v1/bot/console/my-bots';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
