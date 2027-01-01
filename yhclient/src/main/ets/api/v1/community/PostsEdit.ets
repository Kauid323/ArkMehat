import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityPostsEditRequest {
  postId: number;
  title: string;
  content: string;
  contentType: number;
}

export interface CommunityPostsEditResult {
  id?: number;
}

export class PostsEdit extends DataEndpoint<CommunityPostsEditRequest, CommunityPostsEditResult> {
  readonly path: string = '/v1/community/posts/edit';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
