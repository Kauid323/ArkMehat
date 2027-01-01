import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityBaFollowingBaListRequest {
  typ: number;
  size: number;
  page: number;
}

export interface CommunityBaFollowingBaListResultBaItem {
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

export interface CommunityBaFollowingBaListResult {
  ba?: Array<CommunityBaFollowingBaListResultBaItem>;
  total?: number;
}

export class BaFollowingBaList extends DataEndpoint<CommunityBaFollowingBaListRequest, CommunityBaFollowingBaListResult> {
  readonly path: string = '/v1/community/ba/following-ba-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
