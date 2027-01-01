import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface BotRemoveFollowerRequest {
  botId: string;
  userId: string;
}

export class RemoveFollower extends ServiceEndpoint<BotRemoveFollowerRequest, void> {
  readonly path: string = '/v1/bot/remove-follower';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
