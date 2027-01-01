import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityPostsDeleteRequest {
  postId: number;
}

export class PostsDelete extends ServiceEndpoint<CommunityPostsDeleteRequest, void> {
  readonly path: string = '/v1/community/posts/delete';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
