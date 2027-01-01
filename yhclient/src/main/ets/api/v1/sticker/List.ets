import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface StickerListResultStickerPacksItemStickerItemsItem {
  id?: number;
  name?: string;
  url?: string;
  stickerPackId?: number;
  createBy?: string;
  createTime?: number;
  delFlag?: number;
}

export interface StickerListResultStickerPacksItem {
  id?: number;
  name?: string;
  createBy?: string;
  createTime?: number;
  delFlag?: number;
  userCount?: number;
  hot?: number;
  uuid?: string;
  updateTime?: number;
  sort?: number;
  stickerItems?: Array<StickerListResultStickerPacksItemStickerItemsItem>;
}

export interface StickerListResult {
  stickerPacks?: Array<StickerListResultStickerPacksItem>;
}

export class List extends DataEndpoint<void, StickerListResult> {
  readonly path: string = '/v1/sticker/list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
