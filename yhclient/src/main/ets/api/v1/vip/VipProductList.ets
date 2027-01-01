import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface VipVipProductListRequest {
  platform: string;
}

export interface VipVipProductListResultListItem {
  id?: number;
  name?: string;
  description?: string;
  price?: number;
  priceOriginal?: number;
  day?: number;
  productId?: string;
}

export interface VipVipProductListResult {
  list?: Array<VipVipProductListResultListItem>;
  qrCodeUrl?: string;
}

export class VipProductList extends DataEndpoint<VipVipProductListRequest, VipVipProductListResult> {
  readonly path: string = '/v1/vip/vip-product-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
