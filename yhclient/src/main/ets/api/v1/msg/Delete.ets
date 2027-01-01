import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface MsgDeleteRequest {
  chatId: string;
  msgId: string;
  chatType: number;
}

export class Delete extends ServiceEndpoint<MsgDeleteRequest, void> {
  readonly path: string = '/v1/msg/delete';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
