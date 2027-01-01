import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface UserRecommendResultBotListItem {
  chatId?: string;
  chatType?: string;
  headcount?: string;
  nickname?: string;
  introduction?: string;
  introductions?: string;
  avatarUrl?: string;
  isAdd?: number;
  isApply?: number;
  alwaysAgree?: number;
}

export interface UserRecommendResult {
  botList?: Array<UserRecommendResultBotListItem>;
}

export class Recommend extends DataEndpoint<void, UserRecommendResult> {
  readonly path: string = '/v1/user/recommend';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
