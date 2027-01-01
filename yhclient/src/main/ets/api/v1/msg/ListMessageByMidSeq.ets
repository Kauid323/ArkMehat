import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { encodeBySeq } from '../../../protocol/msg/MessageListProto';
import { mapMessages } from './ListMessage';
import type { ListMessageResult } from './ListMessage';

export interface MessageLookupRequest {
  chatType: number;
  chatId: string;
  msgId: string;
  size?: number;
  sequence?: number;
  beforeSize?: number;
  afterSize?: number;
}

// Unlike list-message, this endpoint includes the requested message itself.
export class ListMessageByMidSeq extends ProtoEndpoint<MessageLookupRequest, ListMessageResult> {
  readonly path: string = '/v1/msg/list-message-by-mid-seq';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: MessageLookupRequest): Uint8Array {
    return encodeBySeq(request.chatType, request.chatId, request.size ?? 1, request.sequence,
      request.beforeSize ?? 1, request.afterSize, request.msgId);
  }

  decodeProto(bytes: Uint8Array): ListMessageResult {
    return mapMessages(bytes);
  }
}
