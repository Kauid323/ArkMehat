import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityPostsPostCollectRequest {
  id: number;
}

export class PostsPostCollect extends ServiceEndpoint<CommunityPostsPostCollectRequest, void> {
  readonly path: string = '/v1/community/posts/post-collect';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
