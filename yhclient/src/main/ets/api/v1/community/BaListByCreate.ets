import { DataEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityBaListByCreateRequest {
  userId: string;
}

export interface CommunityBaListByCreateResultBaItem {
  id?: number;
  name?: string;
  avatar?: string;
}

export interface CommunityBaListByCreateResult {
  ba?: Array<CommunityBaListByCreateResultBaItem>;
}

export class BaListByCreate extends DataEndpoint<CommunityBaListByCreateRequest, CommunityBaListByCreateResult> {
  readonly path: string = '/v1/community/ba/list-by-create';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
