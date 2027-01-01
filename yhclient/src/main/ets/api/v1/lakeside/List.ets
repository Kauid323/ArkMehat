import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface LakesideListRequest {
  tab: number;
  cursor: string;
  keyword: string;
  size: number;
  excludeCommunity: boolean;
}

export interface LakesideListResultListItemContent {
  caption?: string;
  coverMode?: number;
}

export interface LakesideListResultListItemPublisher {
  userId?: string;
  nickname?: string;
  avatarUrl?: string;
}

export interface LakesideListResultListItemSource {
  avatarUrl?: string;
  chatId?: string;
  headcount?: number;
  introduction?: string;
  nickname?: string;
}

export interface LakesideListResultListItem {
  content?: LakesideListResultListItemContent;
  id?: string;
  mine?: boolean;
  publishTime?: number;
  publisher?: LakesideListResultListItemPublisher;
  source?: LakesideListResultListItemSource;
  sourceId?: string;
  type?: number;
}

export interface LakesideListResult {
  hasMore?: boolean;
  list?: Array<LakesideListResultListItem>;
  nextCursor?: string;
}

export class List extends DataEndpoint<LakesideListRequest, LakesideListResult> {
  readonly path: string = '/v1/lakeside/list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
