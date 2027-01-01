import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { decodeThinResponse, encodeRecall } from '../../../protocol/msg/RecallMessageProto';
export interface RecallMessageRequest { msgIds: string[]; chatId: string; chatType: number; }
export class RecallMsg extends ProtoEndpoint<RecallMessageRequest, void> {
  readonly path = '/v1/msg/recall-msg'; readonly method = HttpMethod.POST; readonly auth = AuthPolicy.Required;
  encodeRequest(request: RecallMessageRequest): Uint8Array { return encodeRecall(request.msgIds, request.chatId, request.chatType); }
  decodeProto(bytes: Uint8Array): void { decodeThinResponse(bytes); }
}
