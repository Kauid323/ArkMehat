import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityPostsPostRewardRequest {
  postId: number;
  recvId: string;
  amount: number;
}

export class PostsPostReward extends ServiceEndpoint<CommunityPostsPostRewardRequest, void> {
  readonly path: string = '/v1/community/posts/post-reward';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
