import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CoinShopProductDetailRequest {
  id: number;
}

export interface CoinShopProductDetailResultProduct {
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

export interface CoinShopProductDetailResult {
  product?: CoinShopProductDetailResultProduct;
}

export class ShopProductDetail extends DataEndpoint<CoinShopProductDetailRequest, CoinShopProductDetailResult> {
  readonly path: string = '/v1/coin/shop/product-detail';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
