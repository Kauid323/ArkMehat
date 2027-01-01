import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface GroupRemoveBotRequest {
  groupId: string;
  botId: string;
}

export class RemoveBot extends ServiceEndpoint<GroupRemoveBotRequest, void> {
  readonly path: string = '/v1/group/remove-bot';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
