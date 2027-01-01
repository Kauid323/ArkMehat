import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityPostsCreateRequest {
  baId: number;
  groupId: string;
  title: string;
  content: string;
  contentType: number;
  draftId: number;
}

export interface CommunityPostsCreateResult {
  audioUrl?: number;
}

export class PostsCreate extends DataEndpoint<CommunityPostsCreateRequest, CommunityPostsCreateResult> {
  readonly path: string = '/v1/community/posts/create';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
