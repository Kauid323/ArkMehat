import { ApiError, ApiErrorKind } from '../../../network/ApiError';
import { JsonEndpoint } from '../../../network/JsonEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CheckGetLatestVersionRequest {
  packageInfo: string;
  platform: string;
  deviceinfo: string;
  deviceId: string;
  userId?: string;
}

export interface CheckGetLatestVersionResult {
  ApkMd5?: string;
  ApkSize?: number;
  Code?: number;
  DownloadUrl?: string;
  Level?: number;
  Message?: string;
  ModifyContent?: string;
  UpdateStatus?: number;
  VersionCode?: number;
  VersionName?: string;
}

export class GetLatestVersion extends JsonEndpoint<CheckGetLatestVersionRequest, CheckGetLatestVersionResult, CheckGetLatestVersionResult> {
  readonly path: string = '/v1/check/get-latest-version';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.None;

  mapResponse(response: CheckGetLatestVersionResult): CheckGetLatestVersionResult {
    if (typeof response.Code !== 'number') {
      throw new ApiError(ApiErrorKind.Decode, '缺少更新状态');
    }
    if (response.Code !== 0) {
      throw new ApiError(ApiErrorKind.Business, response.Message || '检查更新失败', 0, response.Code);
    }
    return response;
  }
}
