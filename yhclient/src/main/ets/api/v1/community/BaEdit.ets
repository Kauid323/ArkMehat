import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityBaEditRequest {
  baId: number;
  name: string;
  avatar: string;
}

export class BaEdit extends ServiceEndpoint<CommunityBaEditRequest, void> {
  readonly path: string = '/v1/community/ba/edit';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
