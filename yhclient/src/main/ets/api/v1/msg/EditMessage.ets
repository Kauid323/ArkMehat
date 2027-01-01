import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { decodeThinResponse } from '../../../protocol/msg/RecallMessageProto';
import type { SendMessageRequest } from './SendMessage';
import { encodeMessage } from '../../../protocol/msg/SendMessageProto';

export class EditMessage extends ProtoEndpoint<SendMessageRequest, void> {
  readonly path: string = '/v1/msg/edit-message';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: SendMessageRequest): Uint8Array {
    return encodeMessage(request);
  }

  decodeProto(bytes: Uint8Array): void {
    decodeThinResponse(bytes);
  }
}
