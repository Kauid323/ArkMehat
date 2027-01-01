import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface UserRecommendListRequest {
  category: string;
  keyword: string;
  size: number;
  page: number;
}

export interface UserRecommendListResultGroupListItem {
  chatId?: string;
  banId?: number;
  nickname?: string;
  introduction?: string;
  avatarUrl?: string;
  headcount?: number;
  createTime?: number;
}

export interface UserRecommendListResult {
  groupList?: Array<UserRecommendListResultGroupListItem>;
}

export class RecommendList extends DataEndpoint<UserRecommendListRequest, UserRecommendListResult> {
  readonly path: string = '/v1/user/recommend-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
