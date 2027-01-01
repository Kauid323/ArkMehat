import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CaptchaGetResultMasterSize {
  height?: number;
  width?: number;
}

export interface CaptchaGetResultTileSize {
  height?: number;
  width?: number;
}

export interface CaptchaGetResult {
  id?: string;
  master_image?: string;
  master_size?: CaptchaGetResultMasterSize;
  tile_image?: string;
  tile_size?: CaptchaGetResultTileSize;
  tile_y?: number;
  type?: string;
}

export class Get extends DataEndpoint<void, CaptchaGetResult> {
  readonly path: string = '/v1/captcha/get';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.None;
}
