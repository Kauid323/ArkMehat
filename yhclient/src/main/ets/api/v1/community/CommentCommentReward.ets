import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityCommentCommentRewardRequest {
  postId: number;
  commentId: number;
  amount: number;
}

export class CommentCommentReward extends ServiceEndpoint<CommunityCommentCommentRewardRequest, void> {
  readonly path: string = '/v1/community/comment/comment-reward';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
