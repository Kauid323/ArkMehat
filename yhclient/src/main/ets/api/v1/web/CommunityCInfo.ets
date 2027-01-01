import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { RequestTarget } from '../../../network/RequestContext';

export interface WebCommunityCInfoRequest {
  id: number;
}

export interface WebCommunityCInfoResultBa {
  id?: number;
  name?: string;
  avatar?: string;
  delTime?: number;
  createTime?: number;
  lastActive?: number;
  memberNum?: number;
  postNum?: number;
  groupNum?: number;
  createTimeText?: string;
  isFollowed?: string;
}

export interface WebCommunityCInfoResult {
  ba?: WebCommunityCInfoResultBa;
}

export class CommunityCInfo extends DataEndpoint<WebCommunityCInfoRequest, WebCommunityCInfoResult> {
  readonly path: string = '/v1/community/c/info';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.None;
  readonly target: RequestTarget = RequestTarget.Web;
}
