import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface BotBotDetailRequest {
  id: string;
}

export interface BotBotDetailResultBot {
  id?: number;
  botId?: string;
  nickname?: string;
  nicknameId?: number;
  avatarId?: number;
  avatarUrl?: string;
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
  banId?: number;
  uri?: string;
}

export interface BotBotDetailResultGroupsItem {
  id?: number;
  groupId?: string;
  name?: string;
  introduction?: string;
  createBy?: string;
  createTime?: number;
  avatarId?: number;
  del_flag?: number;
  avatarUrl?: string;
  headcount?: number;
  readHistory?: number;
  alwaysAgree?: number;
  categoryId?: number;
  category?: string;
  private?: number;
  banId?: number;
  gag?: number;
  gagBy?: string;
  msgTypeLimit?: string;
}

export interface BotBotDetailResult {
  bot?: BotBotDetailResultBot;
  groups?: Array<BotBotDetailResultGroupsItem>;
  msg?: string;
}

export class BotDetail extends DataEndpoint<BotBotDetailRequest, BotBotDetailResult> {
  readonly path: string = '/v1/bot/bot-detail';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
