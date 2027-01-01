import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { mapMessages } from './ListMessage';
import type { ListMessageResult } from './ListMessage';
import { ProtoWriter } from '../../../protocol/ProtoWriter';

export interface MsgListMessageBySeqRequest {
  size: number;
  sequence: number;
  chatType: number;
  chatId: string;
  beforeSize?: number;
  afterSize?: number;
  msgId?: string;
}

export class ListMessageBySeq extends ProtoEndpoint<MsgListMessageBySeqRequest, ListMessageResult> {
  readonly path: string = '/v1/msg/list-message-by-seq';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: MsgListMessageBySeqRequest): Uint8Array {
    const writer = new ProtoWriter();
    writer.writeInt32(2, request.size);
    writer.writeInt32(3, request.sequence);
    writer.writeInt32(4, request.chatType);
    writer.writeString(5, request.chatId);
    if (request.beforeSize !== undefined) {
      writer.writeInt32(6, request.beforeSize);
    }
    if (request.afterSize !== undefined) {
      writer.writeInt32(7, request.afterSize);
    }
    if (request.msgId !== undefined) {
      writer.writeString(8, request.msgId);
    }
    return writer.toBytes();
  }

  decodeProto(bytes: Uint8Array): ListMessageResult {
    return mapMessages(bytes);
  }
}
