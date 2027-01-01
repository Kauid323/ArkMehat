import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface StickerDetailRequest {
  id: number;
}

export interface StickerDetailResultStickerPackStickerItemsItem {
  id?: number;
  name?: string;
  url?: string;
  stickerPackId?: number;
  createBy?: string;
  createTime?: number;
  delFlag?: number;
}

export interface StickerDetailResultStickerPack {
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
  stickerItems?: Array<StickerDetailResultStickerPackStickerItemsItem>;
}

export interface StickerDetailResultUser {
  id?: number;
  user_id?: string;
  nickname?: string;
  avatar_url?: string;
}

export interface StickerDetailResult {
  stickerPack?: StickerDetailResultStickerPack;
  user?: StickerDetailResultUser;
}

export class Detail extends DataEndpoint<StickerDetailRequest, StickerDetailResult> {
  readonly path: string = '/v1/sticker/detail';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
