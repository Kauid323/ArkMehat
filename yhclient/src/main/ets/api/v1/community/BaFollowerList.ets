import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityBaFollowerListRequest {
  id: number;
  size: number;
  page: number;
  memberName: string;
}

export interface CommunityBaFollowerListResultFollowersItem {
  id?: number;
  baId?: number;
  userId?: string;
  delTime?: number;
  followSource?: number;
  createTime?: number;
  userLevel?: number;
  nickname?: string;
  avatarUrl?: string;
  vipUserid?: string;
  vipEndTime?: number;
}

export interface CommunityBaFollowerListResult {
  followers?: Array<CommunityBaFollowerListResultFollowersItem>;
  total?: number;
}

export class BaFollowerList extends DataEndpoint<CommunityBaFollowerListRequest, CommunityBaFollowerListResult> {
  readonly path: string = '/v1/community/ba/follower-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
