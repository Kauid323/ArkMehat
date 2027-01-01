import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunitySetBlackListRequest {
  isAdd: number;
  authorId: string;
}

export class SetBlackList extends ServiceEndpoint<CommunitySetBlackListRequest, void> {
  readonly path: string = '/v1/community/set-black-list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
