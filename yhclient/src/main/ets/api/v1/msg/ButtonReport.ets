import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { decodeThinResponse } from '../../../protocol/msg/RecallMessageProto';
import { ProtoWriter } from '../../../protocol/ProtoWriter';

export interface MsgButtonReportRequest {
  msgId: string;
  chatType: number;
  chatId: string;
  senderId: string;
  value: string;
}

export class ButtonReport extends ProtoEndpoint<MsgButtonReportRequest, void> {
  readonly path: string = '/v1/msg/button-report';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: MsgButtonReportRequest): Uint8Array {
    const writer = new ProtoWriter();
    writer.writeString(2, request.msgId);
    writer.writeInt32(3, request.chatType);
    writer.writeString(4, request.chatId);
    writer.writeString(5, request.senderId);
    writer.writeString(6, request.value);
    return writer.toBytes();
  }

  decodeProto(bytes: Uint8Array): void {
    decodeThinResponse(bytes);
  }
}
