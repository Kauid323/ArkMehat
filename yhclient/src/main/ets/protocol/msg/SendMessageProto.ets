import { ProtoReader } from '../ProtoReader';
import { ProtoWriter } from '../ProtoWriter';
import { checkResponseHeader, decodeResponseHeader } from '../ResponseHeader';
import type { ResponseHeaderData } from '../ResponseHeader';

export function encodeText(msgId: string, chatId: string, chatType: number, text: string): Uint8Array {
  const content = new ProtoWriter();
  content.writeString(1, text);
  const writer = new ProtoWriter();
  writer.writeString(2, msgId);
  writer.writeString(3, chatId);
  writer.writeInt32(4, chatType);
  writer.writeMessage(5, content.toBytes());
  writer.writeInt32(6, 1);
  return writer.toBytes();
}

export function decodeSequence(bytes: Uint8Array): number {
  const reader = new ProtoReader(bytes);
  let header: ResponseHeaderData | undefined = undefined;
  let sequence = 0;
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      header = decodeResponseHeader(reader.readBytes());
    } else if (tag.fieldNumber === 2 && tag.wireType === 0) {
      sequence = reader.readInt64();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  checkResponseHeader(header);
  return sequence;
}
