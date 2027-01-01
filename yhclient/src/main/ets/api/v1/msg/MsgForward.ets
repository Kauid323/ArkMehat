import { ServiceEndpoint } from '../ServiceEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';

export interface MsgMsgForwardRequestReceiveItem {
  chatId: string;
  chatType: number;
}

export interface MsgMsgForwardRequest {
  msgId: string;
  chatType: number;
  receive: Array<MsgMsgForwardRequestReceiveItem>;
}

export class MsgForward extends ServiceEndpoint<MsgMsgForwardRequest, void> {
  readonly path: string = '/v1/msg/msg-forward';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;
}
