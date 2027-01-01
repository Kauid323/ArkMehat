import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityBaManageSettingRequest {
  baId: number;
  userId: string;
  userLevel: number;
}

export class BaManageSetting extends ServiceEndpoint<CommunityBaManageSettingRequest, void> {
  readonly path: string = '/v1/community/ba/manage-setting';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
