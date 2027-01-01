import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityPostsCancelDraftRequest {
  draftId: number;
}

export class PostsCancelDraft extends ServiceEndpoint<CommunityPostsCancelDraftRequest, void> {
  readonly path: string = '/v1/community/posts/cancel-draft';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
