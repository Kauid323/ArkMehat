import { ProtoWriter } from '../ProtoWriter';
import { ProtoReader } from '../ProtoReader';
import { checkResponseHeader, decodeResponseHeader } from '../ResponseHeader';
import type { ResponseHeaderData } from '../ResponseHeader';

export function encodeRecall(ids: string[], chatId: string, chatType: number): Uint8Array {
  const writer = new ProtoWriter();
  for (const id of ids) { writer.writeString(2, id); }
  writer.writeString(3, chatId);
  writer.writeInt32(4, chatType);
  return writer.toBytes();
}

export function decodeThinResponse(bytes: Uint8Array): void {
  const reader = new ProtoReader(bytes);
  let header: ResponseHeaderData | undefined = undefined;
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) { header = decodeResponseHeader(reader.readBytes()); }
    else { reader.skipField(tag.wireType); }
  }
  checkResponseHeader(header);
}
