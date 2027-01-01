import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityBaManageRequest {
  baId: number;
  visibleRange: number;
  publishAuthority: number;
}

export class BaManage extends ServiceEndpoint<CommunityBaManageRequest, void> {
  readonly path: string = '/v1/community/ba/manage';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
