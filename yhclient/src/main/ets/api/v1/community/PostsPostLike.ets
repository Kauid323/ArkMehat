import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityPostsPostLikeRequest {
  id: number;
}

export class PostsPostLike extends ServiceEndpoint<CommunityPostsPostLikeRequest, void> {
  readonly path: string = '/v1/community/posts/post-like';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
