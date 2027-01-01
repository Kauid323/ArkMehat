import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { RequestTarget } from '../../../network/RequestContext';

export interface WebGroupGroupInfoRequest {
  groupId: string;
}

export interface WebGroupGroupInfoResultGroupGroupBotRelBotCheckChatInfoRecord {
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

export interface WebGroupGroupInfoResultGroupGroupBotRelBot {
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
  checkChatInfoRecord?: WebGroupGroupInfoResultGroupGroupBotRelBotCheckChatInfoRecord;
}

export interface WebGroupGroupInfoResultGroupGroupBotRel {
  id?: number;
  groupId?: string;
  botId?: string;
  delFlag?: number;
  createTime?: number;
  updateTsime?: number;
  bot?: WebGroupGroupInfoResultGroupGroupBotRelBot;
}

export interface WebGroupGroupInfoResultGroupCheckChatInfoRecord {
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

export interface WebGroupGroupInfoResultGroup {
  id?: number;
  groupId?: string;
  name?: string;
  introduction?: string;
  createBy?: string;
  createTime?: number;
  avatarId?: number;
  avatarUrl?: string;
  headcount?: number;
  readHistory?: number;
  category?: string;
  uri?: string;
  groupBotRel?: WebGroupGroupInfoResultGroupGroupBotRel;
  checkChatInfoRecord?: WebGroupGroupInfoResultGroupCheckChatInfoRecord;
}

export interface WebGroupGroupInfoResult {
  group?: WebGroupGroupInfoResultGroup;
}

export class GroupGroupInfo extends DataEndpoint<WebGroupGroupInfoRequest, WebGroupGroupInfoResult> {
  readonly path: string = '/v1/group/group-info';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.None;
  readonly target: RequestTarget = RequestTarget.Web;
}
