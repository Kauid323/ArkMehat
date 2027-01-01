import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import type { SentAttachment } from '../../qiniu/UploadObject';
import { encodeMessage, decodeSequence } from '../../../protocol/msg/SendMessageProto';

export interface SendMessageRequest {
  chatId: string;
  chatType: number;
  msgId: string;
  text: string;
  attachment?: SentAttachment;
}

export interface SendMessageResult {
  sequence: number;
}

export class SendMessage extends ProtoEndpoint<SendMessageRequest, SendMessageResult> {
  readonly path: string = '/v1/msg/send-message';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: SendMessageRequest): Uint8Array {
    return encodeMessage(request.msgId, request.chatId, request.chatType, request.text, request.attachment);
  }

  decodeProto(bytes: Uint8Array): SendMessageResult {
    return { sequence: decodeSequence(bytes) };
  }
}
