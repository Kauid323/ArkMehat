import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CoinShopProductRecommendRequest {
  size: number;
  page: number;
}

export interface CoinShopProductRecommendResultListItem {
  id?: number;
  type?: number;
  cycle?: number;
  info?: string;
  name?: string;
  imageUrls?: string;
  price?: number;
  priceVip?: number;
  stock?: number;
  sale?: number;
  description?: string;
  delTime?: number;
  createTime?: number;
  lastUpdate?: number;
}

export interface CoinShopProductRecommendResult {
  list?: Array<CoinShopProductRecommendResultListItem>;
  total?: number;
}

export class ShopProductRecommend extends DataEndpoint<CoinShopProductRecommendRequest, CoinShopProductRecommendResult> {
  readonly path: string = '/v1/coin/shop/product-recommend';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
