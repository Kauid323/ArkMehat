import { writeContent } from './MessageContent';
import type { MessageContent } from './MessageContent';
import { ProtoReader } from '../ProtoReader';
import { ProtoWriter } from '../ProtoWriter';
import { checkResponseHeader, decodeResponseHeader } from '../ResponseHeader';
import type { ResponseHeaderData } from '../ResponseHeader';
import type { SentAttachment } from '../../api/qiniu/UploadObject';

export interface OutgoingMessage {
  msgId: string;
  chatId: string;
  chatType: number;
  text: string;
  attachment?: SentAttachment;
  instructionId?: number;
  parentId?: string;
  contentType?: number;
  content?: MessageContent;
}

export function encodeMessage(request: OutgoingMessage): Uint8Array {
  const attachment = request.attachment;
  const content = new ProtoWriter();
  if (request.content) {
    writeContent(content, request.content);
  }
  if (!attachment) {
    if (request.content?.text === undefined && (request.text || !request.content)) {
      content.writeString(1, request.text);
    }
  } else if (attachment.type === 2) {
    content.writeString(9, attachment.key);
    content.writeInt64(18, attachment.size);
    content.writeInt64(33, attachment.width);
    content.writeInt64(34, attachment.height);
  } else if (attachment.type === 4) {
    content.writeString(4, attachment.name);
    content.writeString(5, attachment.key);
    content.writeInt64(18, attachment.size);
  } else if (attachment.type === 11) {
    content.writeString(21, attachment.key);
    if (attachment.duration !== undefined) {
      content.writeInt64(22, attachment.duration);
    }
  } else {
    content.writeString(19, attachment.key);
    if (attachment.duration !== undefined) {
      content.writeInt64(20, attachment.duration);
    }
  }
  const writer = new ProtoWriter();
  writer.writeString(2, request.msgId);
  writer.writeString(3, request.chatId);
  writer.writeInt32(4, request.chatType);
  writer.writeMessage(5, content.toBytes());
  writer.writeInt32(6, attachment?.type ?? request.contentType ?? 1);
  if (request.instructionId !== undefined) {
    writer.writeInt64(7, request.instructionId);
  }
  if (request.parentId) {
    writer.writeString(8, request.parentId);
  }
  if (attachment) {
    const media = new ProtoWriter();
    media.writeString(1, attachment.key);
    media.writeString(2, attachment.hash);
    media.writeString(3, attachment.mime);
    media.writeInt64(5, attachment.height);
    media.writeInt64(6, attachment.width);
    media.writeInt64(7, attachment.size);
    media.writeString(8, attachment.key);
    media.writeString(9, attachment.extension);
    writer.writeMessage(9, media.toBytes());
  }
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
