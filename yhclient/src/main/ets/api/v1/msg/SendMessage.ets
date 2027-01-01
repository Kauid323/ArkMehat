import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import type { OutgoingMessage } from '../../../protocol/msg/SendMessageProto';
import { encodeMessage, decodeSequence } from '../../../protocol/msg/SendMessageProto';

export type SendMessageRequest = OutgoingMessage;

export interface SendMessageResult {
  sequence: number;
}

export class SendMessage extends ProtoEndpoint<SendMessageRequest, SendMessageResult> {
  readonly path: string = '/v1/msg/send-message';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: SendMessageRequest): Uint8Array {
    return encodeMessage(request);
  }

  decodeProto(bytes: Uint8Array): SendMessageResult {
    return { sequence: decodeSequence(bytes) };
  }
}
