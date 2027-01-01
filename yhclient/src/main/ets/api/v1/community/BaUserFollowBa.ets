import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityBaUserFollowBaRequest {
  baId: number;
  followSource: number;
}

export class BaUserFollowBa extends ServiceEndpoint<CommunityBaUserFollowBaRequest, void> {
  readonly path: string = '/v1/community/ba/user-follow-ba';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
