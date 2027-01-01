import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { ProtoReader } from '../../../protocol/ProtoReader';
import { decodeResponseHeader, checkResponseHeader } from '../../../protocol/ResponseHeader';
import type { ResponseHeaderData } from '../../../protocol/ResponseHeader';
import { ProtoWriter } from '../../../protocol/ProtoWriter';

export interface BotBoardRequest {
  id: string;
  chatType: number;
}

export class BotBoardBotBoardMessage {
  botId: string = '';
  chatId: string = '';
  chatType: number = 0;
  content: string = '';
  contentType: number = 0;
  sendTime: number = 0;
  botNickname: string = '';
}

function readBotBoardBotBoardMessage(bytes: Uint8Array): BotBoardBotBoardMessage {
  const reader = new ProtoReader(bytes);
  const value = new BotBoardBotBoardMessage();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      value.botId = reader.readString();
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.chatId = reader.readString();
    } else if (tag.fieldNumber === 3 && tag.wireType === 0) {
      value.chatType = reader.readInt32();
    } else if (tag.fieldNumber === 4 && tag.wireType === 2) {
      value.content = reader.readString();
    } else if (tag.fieldNumber === 5 && tag.wireType === 0) {
      value.contentType = reader.readInt32();
    } else if (tag.fieldNumber === 6 && tag.wireType === 0) {
      value.sendTime = reader.readInt64();
    } else if (tag.fieldNumber === 7 && tag.wireType === 2) {
      value.botNickname = reader.readString();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return value;
}

export class BotBoardResult {
  data?: BotBoardBotBoardMessage;
}

function readBotBoardResult(bytes: Uint8Array): BotBoardResult {
  const reader = new ProtoReader(bytes);
  const value = new BotBoardResult();
  let header: ResponseHeaderData | undefined = undefined;
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      header = decodeResponseHeader(reader.readBytes());
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.data = readBotBoardBotBoardMessage(reader.readBytes());
    } else {
      reader.skipField(tag.wireType);
    }
  }
  checkResponseHeader(header);
  return value;
}

export class Board extends ProtoEndpoint<BotBoardRequest, BotBoardResult> {
  readonly path: string = '/v1/bot/board';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: BotBoardRequest): Uint8Array {
    const writer = new ProtoWriter();
    writer.writeString(3, request.id);
    writer.writeInt32(4, request.chatType);
    return writer.toBytes();
  }

  decodeProto(bytes: Uint8Array): BotBoardResult {
    return readBotBoardResult(bytes);
  }
}
