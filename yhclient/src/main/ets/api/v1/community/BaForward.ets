import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface CommunityBaForwardRequestReceiveItem {
  chatId: string;
  chatType: number;
}

export interface CommunityBaForwardRequest {
  baId: number;
  receive: Array<CommunityBaForwardRequestReceiveItem>;
}

export class BaForward extends ServiceEndpoint<CommunityBaForwardRequest, void> {
  readonly path: string = '/v1/community/ba/forward';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
