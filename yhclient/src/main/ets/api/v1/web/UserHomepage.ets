import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { RequestTarget } from '../../../network/RequestContext';

export interface WebUserHomepageRequest {
  userId: string;
}

export interface WebUserHomepageResultUserMedalsItem {
  id?: number;
  name?: string;
  desc?: string;
  imageUrl?: string;
  sort?: number;
}

export interface WebUserHomepageResultUser {
  userId?: string;
  nickname?: string;
  avatarUrl?: string;
  registerTime?: number;
  registerTimeText?: string;
  onLineDay?: number;
  continuousOnLineDay?: number;
  medals?: Array<WebUserHomepageResultUserMedalsItem>;
  isVip?: number;
}

export interface WebUserHomepageResult {
  user?: WebUserHomepageResultUser;
}

export class UserHomepage extends DataEndpoint<WebUserHomepageRequest, WebUserHomepageResult> {
  readonly path: string = '/v1/user/homepage';
  readonly method: HttpMethod = HttpMethod.GET;
  readonly auth: AuthPolicy = AuthPolicy.None;
  readonly target: RequestTarget = RequestTarget.Web;

  requestPath(request: WebUserHomepageRequest): string {
    return this.path + '?' + 'userId=' + encodeURIComponent(String(request.userId));
  }
}
