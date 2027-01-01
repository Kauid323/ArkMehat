import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { mapMessages } from './ListMessage';
import type { ListMessageResult } from './ListMessage';
import { ProtoWriter } from '../../../protocol/ProtoWriter';

export interface MsgPicListMessageByMidSeqRequest {
  imageId: number;
  chatType: number;
  chatId: string;
  earlierQuantities: number;
  latestQuantities: number;
}

export class PicListMessageByMidSeq extends ProtoEndpoint<MsgPicListMessageByMidSeqRequest, ListMessageResult> {
  readonly path: string = '/v1/msg/pic-list-message-by-mid-seq';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: MsgPicListMessageByMidSeqRequest): Uint8Array {
    const writer = new ProtoWriter();
    writer.writeInt64(3, request.imageId);
    writer.writeInt32(4, request.chatType);
    writer.writeString(5, request.chatId);
    writer.writeInt64(6, request.earlierQuantities);
    writer.writeInt64(7, request.latestQuantities);
    return writer.toBytes();
  }

  decodeProto(bytes: Uint8Array): ListMessageResult {
    return mapMessages(bytes);
  }
}
