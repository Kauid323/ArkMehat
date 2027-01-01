import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityBaInfoRequest {
  id: number;
}

export interface CommunityBaInfoResultBa {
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

export interface CommunityBaInfoResult {
  ba?: CommunityBaInfoResultBa;
}

export class BaInfo extends DataEndpoint<CommunityBaInfoRequest, CommunityBaInfoResult> {
  readonly path: string = '/v1/community/ba/info';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
