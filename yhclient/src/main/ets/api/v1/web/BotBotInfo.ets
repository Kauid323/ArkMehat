import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { RequestTarget } from '../../../network/RequestContext';

export interface WebBotBotInfoRequest {
  botId: string;
}

export interface WebBotBotInfoResultBotCheckChatInfoRecord {
  id?: number;
  chatId?: string;
  chatType?: number;
  checkWay?: string;
  reason?: string;
  status?: number;
  createTime?: number;
  updateTime?: number;
  delFlag?: number;
}

export interface WebBotBotInfoResultBot {
  id?: number;
  botId?: string;
  nickname?: string;
  nicknameId?: number;
  avatarId?: number;
  avatarUrl?: string;
  token?: string;
  link?: string;
  introduction?: string;
  createBy?: string;
  createTime?: number;
  headcount?: number;
  private?: number;
  checkChatInfoRecord?: WebBotBotInfoResultBotCheckChatInfoRecord;
}

export interface WebBotBotInfoResult {
  bot?: WebBotBotInfoResultBot;
}

export class BotBotInfo extends DataEndpoint<WebBotBotInfoRequest, WebBotBotInfoResult> {
  readonly path: string = '/v1/bot/bot-info';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.None;
  readonly target: RequestTarget = RequestTarget.Web;
}
