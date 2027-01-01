import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityBaDeleteRequest {
  baId: number;
}

export class BaDelete extends ServiceEndpoint<CommunityBaDeleteRequest, void> {
  readonly path: string = '/v1/community/ba/delete';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
