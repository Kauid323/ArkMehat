import { JsonEndpoint } from '../../../network/JsonEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { RequestTarget } from '../../../network/RequestContext';

export interface MiscQueryUploadHostsRequest {
  ak: string;
  bucket: string;
}

export type MiscQueryUploadHostsResult = Record<string, Object>;

export class QueryUploadHosts extends JsonEndpoint<MiscQueryUploadHostsRequest, MiscQueryUploadHostsResult, MiscQueryUploadHostsResult> {
  readonly path: string = 'https://api.qiniu.com/v4/query';
  readonly method: HttpMethod = HttpMethod.GET;
  readonly auth: AuthPolicy = AuthPolicy.None;
  readonly target: RequestTarget = RequestTarget.Query;

  requestPath(request: MiscQueryUploadHostsRequest): string {
    return this.path + '?' + 'ak=' + encodeURIComponent(String(request.ak)) +
      '&' + 'bucket=' + encodeURIComponent(String(request.bucket));
  }

  mapResponse(response: MiscQueryUploadHostsResult): MiscQueryUploadHostsResult {
    return response;
  }
}
