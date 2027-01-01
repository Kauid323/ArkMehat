import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface BotRemoveGroupRequest {
  botId: string;
  groupId: string;
}

export class RemoveGroup extends ServiceEndpoint<BotRemoveGroupRequest, void> {
  readonly path: string = '/v1/bot/remove-group';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
