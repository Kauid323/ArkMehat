import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CheckCheckVersionRequest {
  packageInfo: string;
  platform: string;
  deviceinfo: string;
  deviceId: string;
}

export interface CheckCheckVersionResult {
  latestDesc?: string;
  latestVersion?: string;
  update?: number;
}

export class CheckVersion extends DataEndpoint<CheckCheckVersionRequest, CheckCheckVersionResult> {
  readonly path: string = '/v1/check/check-version';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.None;
}
