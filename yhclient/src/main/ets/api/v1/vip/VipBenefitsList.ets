import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface VipVipBenefitsListResultListItem {
  id?: number;
  name?: string;
  description?: string;
  target?: string;
  sort?: number;
}

export interface VipVipBenefitsListResult {
  list?: Array<VipVipBenefitsListResultListItem>;
}

export class VipBenefitsList extends DataEndpoint<void, VipVipBenefitsListResult> {
  readonly path: string = '/v1/vip/vip-benefits-list';
  readonly method: HttpMethod = HttpMethod.GET;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
