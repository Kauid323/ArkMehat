import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityPostsCreateDraftRequest {
  baId: number;
  title: string;
  content: string;
  contentType: number;
  draftId: number;
}

export interface CommunityPostsCreateDraftResult {
  id?: number;
}

export class PostsCreateDraft extends DataEndpoint<CommunityPostsCreateDraftRequest, CommunityPostsCreateDraftResult> {
  readonly path: string = '/v1/community/posts/create-draft';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
