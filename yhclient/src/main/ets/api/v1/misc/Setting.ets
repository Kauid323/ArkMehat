import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface MiscSettingResult {
  fileSizeLimitNormal?: number;
  fileeSizeLimitVip?: number;
  imageSizeLimitNormal?: number;
  imageSizeLimitVip?: number;
  videoSizeLimitNormal?: number;
  videoSizeLimitVip?: number;
}

export class Setting extends DataEndpoint<void, MiscSettingResult> {
  readonly path: string = '/v1/misc/setting';
  readonly method: HttpMethod = HttpMethod.GET;
  readonly auth: AuthPolicy = AuthPolicy.None;
}
