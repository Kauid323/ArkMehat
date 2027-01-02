import { encode } from '../../../protocol/Codec';
import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { decodeThinResponse } from '../../../protocol/msg/RecallMessageProto';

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
    return encode('MsgButtonReportRequest', request);
  }

  decodeProto(bytes: Uint8Array): void {
    decodeThinResponse(bytes);
  }
}
