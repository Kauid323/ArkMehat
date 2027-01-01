import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface BotBannerResultBannersItem {
  id?: number;
  title?: string;
  introduction?: string;
  targetId?: string;
  targetUrl?: string;
  imageUrl?: string;
  sort?: number;
  delFlag?: number;
  createTime?: number;
  remark?: string;
  createBy?: number;
  typ?: number;
}

export interface BotBannerResult {
  banners?: Array<BotBannerResultBannersItem>;
}

export class Banner extends DataEndpoint<void, BotBannerResult> {
  readonly path: string = '/v1/bot/banner';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
