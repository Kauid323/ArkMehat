import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityBlackListRequest {
  size: number;
  page: number;
}

export interface CommunityBlackListResultListItem {
  id?: number;
  user_id?: string;
  nickname?: string;
  avatar_url?: string;
}

export interface CommunityBlackListResult {
  list?: Array<CommunityBlackListResultListItem>;
  total?: number;
}

export class BlackList extends DataEndpoint<CommunityBlackListRequest, CommunityBlackListResult> {
  readonly path: string = '/v1/community/black-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
