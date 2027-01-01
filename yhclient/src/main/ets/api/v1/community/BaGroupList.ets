import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityBaGroupListRequest {
  baId: number;
  size: number;
  page: number;
}

export interface CommunityBaGroupListResultGroupsItem {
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
  uri?: string;
  groupBotRel?: Object | null;
}

export interface CommunityBaGroupListResult {
  groups?: Array<CommunityBaGroupListResultGroupsItem>;
  total?: number;
}

export class BaGroupList extends DataEndpoint<CommunityBaGroupListRequest, CommunityBaGroupListResult> {
  readonly path: string = '/v1/community/ba/group-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
