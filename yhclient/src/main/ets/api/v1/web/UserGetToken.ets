import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { RequestTarget } from '../../../network/RequestContext';

export interface WebUserGetTokenRequest {
  token: string;
}

export interface WebUserGetTokenResult {
  token?: string;
}

export class UserGetToken extends DataEndpoint<WebUserGetTokenRequest, WebUserGetTokenResult> {
  readonly path: string = '/v1/user/get-token';
  readonly method: HttpMethod = HttpMethod.GET;
  readonly auth: AuthPolicy = AuthPolicy.None;
  readonly target: RequestTarget = RequestTarget.Web;

  requestPath(request: WebUserGetTokenRequest): string {
    return this.path + '?' + 'token=' + encodeURIComponent(String(request.token));
  }
}
