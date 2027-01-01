import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityPostsEditStickyRequest {
  postId: number;
}

export class PostsEditSticky extends ServiceEndpoint<CommunityPostsEditStickyRequest, void> {
  readonly path: string = '/v1/community/posts/edit-sticky';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
