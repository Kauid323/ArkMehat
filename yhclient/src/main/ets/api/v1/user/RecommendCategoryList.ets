import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface UserRecommendCategoryListRequest {
  appChannel: string;
}

export interface UserRecommendCategoryListResult {
  categories?: Array<string>;
}

export class RecommendCategoryList extends DataEndpoint<UserRecommendCategoryListRequest, UserRecommendCategoryListResult> {
  readonly path: string = '/v1/user/recommend-category-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
