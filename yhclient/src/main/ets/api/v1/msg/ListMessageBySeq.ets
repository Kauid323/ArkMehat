import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { MessageEndpoint } from './ListMessage';
import { encodeBySeq } from '../../../protocol/msg/MessageListProto';

export interface MsgListMessageBySeqRequest {
  size: number;
  sequence: number;
  chatType: number;
  chatId: string;
  beforeSize?: number;
  afterSize?: number;
  msgId?: string;
}

export class ListMessageBySeq extends MessageEndpoint<MsgListMessageBySeqRequest> {
  readonly path: string = '/v1/msg/list-message-by-seq';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: MsgListMessageBySeqRequest): Uint8Array {
    return encodeBySeq(request.chatType, request.chatId, request.size, request.sequence,
      request.beforeSize, request.afterSize, request.msgId);
  }
}
