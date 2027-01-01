import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface BotBotGroupListResultListBotsItem {
  id?: number;
  botId?: string;
  nickname?: string;
  nicknameId?: number;
  avatarId?: number;
  avatarUrl?: string;
  token?: string;
  link?: string;
  type?: number;
  introduction?: string;
  createBy?: string;
  createTime?: number;
  headcount?: number;
  private?: number;
  isStop?: number;
  settingJson?: string;
  del_flag?: number;
  alwaysAgree?: number;
  groupLimit?: number;
  banId?: number;
  linkStop?: number;
  uri?: string;
}

export interface BotBotGroupListResultList {
  bots?: Array<BotBotGroupListResultListBotsItem>;
}

export interface BotBotGroupListResult {
  botsTotal?: number;
  list?: BotBotGroupListResultList;
}

export class BotGroupList extends DataEndpoint<void, BotBotGroupListResult> {
  readonly path: string = '/v1/bot/bot-group-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
