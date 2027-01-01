import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { RequestTarget } from '../../../network/RequestContext';

export interface WebCommunityCFollowingBaListRequest {
  size: number;
  page: number;
}

export interface WebCommunityCFollowingBaListResultBaItem {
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
}

export interface WebCommunityCFollowingBaListResult {
  ba?: Array<WebCommunityCFollowingBaListResultBaItem>;
  total?: number;
}

export class CommunityCFollowingBaList extends DataEndpoint<WebCommunityCFollowingBaListRequest, WebCommunityCFollowingBaListResult> {
  readonly path: string = '/v1/community/c/following-ba-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.None;
  readonly target: RequestTarget = RequestTarget.Web;
}
