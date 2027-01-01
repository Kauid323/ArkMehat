import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { decodeThinResponse } from '../../../protocol/msg/RecallMessageProto';
import type { RecallMessageRequest } from './RecallMsg';
import { encodeRecall } from '../../../protocol/msg/RecallMessageProto';

export class RecallMsgBatch extends ProtoEndpoint<RecallMessageRequest, void> {
  readonly path: string = '/v1/msg/recall-msg-batch';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: RecallMessageRequest): Uint8Array {
    return encodeRecall(request.msgIds, request.chatId, request.chatType);
  }

  decodeProto(bytes: Uint8Array): void {
    decodeThinResponse(bytes);
  }
}
