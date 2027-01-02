import { encode } from '../../../protocol/Codec';
import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { mapMessages } from './ListMessage';
import type { ListMessageResult } from './ListMessage';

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
    return encode('MsgPicListMessageByMidSeqRequest', request);
  }

  decodeProto(bytes: Uint8Array): ListMessageResult {
    return mapMessages(bytes);
  }
}
