import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { RequestTarget } from '../../../network/RequestContext';

export interface WebRssRecommendListResultListItemCategory {
  id?: number;
  name?: string;
  anchor?: string;
  sort?: number;
  delFlag?: number;
}

export interface WebRssRecommendListResultListItem {
  id?: number;
  categoryId?: number;
  title?: string;
  rssUrl?: string;
  description?: string;
  siteUrl?: string;
  lastPubTime?: number;
  sort?: number;
  delFlag?: number;
  lastPubTimeText?: string;
  category?: WebRssRecommendListResultListItemCategory;
}

export interface WebRssRecommendListResult {
  list?: Array<WebRssRecommendListResultListItem>;
  total?: number;
}

export class RssRecommendList extends DataEndpoint<void, WebRssRecommendListResult> {
  readonly path: string = '/v1/rss/recommend-list';
  readonly method: HttpMethod = HttpMethod.GET;
  readonly auth: AuthPolicy = AuthPolicy.None;
  readonly target: RequestTarget = RequestTarget.Web;
}
