import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { RequestTarget } from '../../../network/RequestContext';

export interface WebMiscUpdatesRequest {
  platform: string;
  size: number;
  page: number;
}

export interface WebMiscUpdatesResultUpdatesItem {
  id?: number;
  version?: string;
  platform?: string;
  content?: string;
  createTime?: number;
}

export interface WebMiscUpdatesResult {
  total?: number;
  updates?: Array<WebMiscUpdatesResultUpdatesItem>;
}

export class MiscUpdates extends DataEndpoint<WebMiscUpdatesRequest, WebMiscUpdatesResult> {
  readonly path: string = '/v1/misc/updates';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.None;
  readonly target: RequestTarget = RequestTarget.Web;
}
