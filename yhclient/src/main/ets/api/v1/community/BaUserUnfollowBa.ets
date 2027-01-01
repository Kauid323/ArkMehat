import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityBaUserUnfollowBaRequest {
  baId: number;
}

export class BaUserUnfollowBa extends ServiceEndpoint<CommunityBaUserUnfollowBaRequest, void> {
  readonly path: string = '/v1/community/ba/user-unfollow-ba';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
