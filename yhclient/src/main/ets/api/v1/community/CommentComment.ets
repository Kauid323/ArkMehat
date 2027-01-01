import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityCommentCommentRequest {
  postId: number;
  commentId: number;
  content: string;
}

export class CommentComment extends ServiceEndpoint<CommunityCommentCommentRequest, void> {
  readonly path: string = '/v1/community/comment/comment';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
