import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { RequestTarget } from '../../../network/RequestContext';

export interface WebRssRecommendApplyRequest {
  title: string;
  rssUrl: string;
  siteUrl: string;
  description: string;
}

export class RssRecommendApply extends ServiceEndpoint<WebRssRecommendApplyRequest, void> {
  readonly path: string = '/v1/rss/recommend-apply';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.None;
  readonly target: RequestTarget = RequestTarget.Web;
}
