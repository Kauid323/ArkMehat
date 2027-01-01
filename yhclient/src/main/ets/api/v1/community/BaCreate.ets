import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityBaCreateRequest {
  name: string;
  avatar: string;
}

export interface CommunityBaCreateResult {
  id?: number;
}

export class BaCreate extends DataEndpoint<CommunityBaCreateRequest, CommunityBaCreateResult> {
  readonly path: string = '/v1/community/ba/create';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
