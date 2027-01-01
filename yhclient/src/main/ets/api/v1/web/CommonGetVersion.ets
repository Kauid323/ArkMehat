import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { RequestTarget } from '../../../network/RequestContext';

export interface WebCommonGetVersionResult {
  androidVersion?: string;
  androidVersionDate?: string;
  harmonyVersion?: string;
  harmonyVersionDate?: string;
  iosVersion?: string;
  iosVersionDate?: string;
  linuxVersion?: string;
  linuxVersionDate?: string;
  macosVersion?: string;
  macosVersionDate?: string;
  windowsVersion?: string;
  windowsVersionDate?: string;
}

export class CommonGetVersion extends DataEndpoint<void, WebCommonGetVersionResult> {
  readonly path: string = '/v1/common/get-version';
  readonly method: HttpMethod = HttpMethod.GET;
  readonly auth: AuthPolicy = AuthPolicy.None;
  readonly target: RequestTarget = RequestTarget.Web;
}
