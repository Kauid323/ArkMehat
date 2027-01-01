import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupRecommendListRequest {
  categoryId: number;
  keyword: string;
}

export interface GroupRecommendListResultGroupsItem {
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

export interface GroupRecommendListResult {
  groups?: Array<GroupRecommendListResultGroupsItem>;
}

export class RecommendList extends DataEndpoint<GroupRecommendListRequest, GroupRecommendListResult> {
  readonly path: string = '/v1/group/recommend/list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.None;
}
