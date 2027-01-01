import { ProtoReader } from '../ProtoReader';
import { ProtoWriter } from '../ProtoWriter';
import { checkResponseHeader, decodeResponseHeader } from '../ResponseHeader';
import type { ResponseHeaderData } from '../ResponseHeader';

export interface MessageProto {
  msgId: string;
  senderId: string;
  senderType: number;
  nickname: string;
  avatarUrl: string;
  position: string;
  contentType: number;
  text: string;
  quote: string;
  tip: string;
  imageUrl: string;
  imageName: string;
  imageWidth: number;
  imageHeight: number;
  fileName: string;
  postTitle: string;
  duration: number;
  instruction: string;
  sendTime: number;
  recallTime: number;
  sequence: number;
  updateTime: number;
  editTime: number;
}

export function encodeList(size: number, previous: string, chatType: number, chatId: string): Uint8Array {
  const writer = new ProtoWriter();
  writer.writeInt32(2, size);
  if (previous) {
    writer.writeString(3, previous);
  }
  writer.writeInt32(4, chatType);
  writer.writeString(5, chatId);
  return writer.toBytes();
}

export function encodeByMid(chatType: number, chatId: string, msgId: string): Uint8Array {
  const writer = new ProtoWriter();
  writer.writeInt32(2, 1);
  writer.writeInt32(4, chatType);
  writer.writeString(5, chatId);
  writer.writeInt32(6, 1);
  writer.writeString(8, msgId);
  return writer.toBytes();
}

function decodeSender(reader: ProtoReader, msg: MessageProto): void {
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.wireType === 2 && tag.fieldNumber === 1) {
      msg.senderId = reader.readString();
    } else if (tag.wireType === 0 && tag.fieldNumber === 2) {
      msg.senderType = reader.readInt32();
    } else if (tag.wireType === 2 && tag.fieldNumber === 3) {
      msg.nickname = reader.readString();
    } else if (tag.wireType === 2 && tag.fieldNumber === 4) {
      msg.avatarUrl = reader.readString();
    } else {
      reader.skipField(tag.wireType);
    }
  }
}

function decodeContent(reader: ProtoReader, msg: MessageProto): void {
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.wireType === 0 && tag.fieldNumber === 22) {
      msg.duration = reader.readInt64();
    } else if (tag.wireType === 0 && tag.fieldNumber === 33) {
      msg.imageWidth = reader.readInt64();
    } else if (tag.wireType === 0 && tag.fieldNumber === 34) {
      msg.imageHeight = reader.readInt64();
    } else if (tag.wireType !== 2) {
      reader.skipField(tag.wireType);
    } else if (tag.fieldNumber === 1) {
      msg.text = reader.readString();
    } else if (tag.fieldNumber === 3) {
      msg.imageUrl = reader.readString();
    } else if (tag.fieldNumber === 9) {
      msg.imageName = reader.readString();
    } else if (tag.fieldNumber === 4) {
      msg.fileName = reader.readString();
    } else if (tag.fieldNumber === 8) {
      msg.quote = reader.readString();
    } else if (tag.fieldNumber === 11) {
      msg.postTitle = reader.readString();
    } else if (tag.fieldNumber === 37 || tag.fieldNumber === 32) {
      msg.tip = reader.readString();
    } else {
      reader.skipField(tag.wireType);
    }
  }
}

function decodeInstruction(reader: ProtoReader): string {
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 2 && tag.wireType === 2) {
      return reader.readString();
    }
    reader.skipField(tag.wireType);
  }
  return '';
}

function emptyMessage(): MessageProto {
  return {
    msgId: '', senderId: '', senderType: 0, nickname: '', avatarUrl: '', position: '', contentType: 0,
    imageUrl: '', imageName: '', imageWidth: 0, imageHeight: 0,
    text: '', quote: '', tip: '', fileName: '', postTitle: '', duration: 0, instruction: '',
    sendTime: 0, recallTime: 0, sequence: 0, updateTime: 0, editTime: 0
  };
}

function decodeItem(reader: ProtoReader): MessageProto {
  const msg = emptyMessage();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.wireType === 2 && tag.fieldNumber === 1) {
      msg.msgId = reader.readString();
    } else if (tag.wireType === 2 && tag.fieldNumber === 2) {
      decodeSender(new ProtoReader(reader.readBytes()), msg);
    } else if (tag.wireType === 2 && tag.fieldNumber === 3) {
      msg.position = reader.readString();
    } else if (tag.wireType === 0 && tag.fieldNumber === 4) {
      msg.contentType = reader.readInt32();
    } else if (tag.wireType === 2 && tag.fieldNumber === 5) {
      decodeContent(new ProtoReader(reader.readBytes()), msg);
    } else if (tag.wireType === 0 && tag.fieldNumber === 6) {
      msg.sendTime = reader.readInt64();
    } else if (tag.wireType === 2 && tag.fieldNumber === 7) {
      msg.instruction = decodeInstruction(new ProtoReader(reader.readBytes()));
    } else if (tag.wireType === 0 && tag.fieldNumber === 8) {
      msg.recallTime = reader.readInt64();
    } else if (tag.wireType === 0 && tag.fieldNumber === 10) {
      msg.sequence = reader.readInt64();
    } else if (tag.wireType === 0 && tag.fieldNumber === 11) {
      msg.updateTime = reader.readInt64();
    } else if (tag.wireType === 0 && tag.fieldNumber === 12) {
      msg.editTime = reader.readInt64();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return msg;
}

export function decodeList(bytes: Uint8Array): MessageProto[] {
  const reader = new ProtoReader(bytes);
  let header: ResponseHeaderData | undefined = undefined;
  const items: MessageProto[] = [];
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      header = decodeResponseHeader(reader.readBytes());
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      items.push(decodeItem(new ProtoReader(reader.readBytes())));
    } else {
      reader.skipField(tag.wireType);
    }
  }
  checkResponseHeader(header);
  return items;
}

export class PushProto {
  chatId: string = '';
  recvId: string = '';
  chatType: number = 0;
  item: MessageProto = emptyMessage();
}

// PushMessage has no position field. In particular, recv_id (3) is NOT the chat ID.
export function decodePush(bytes: Uint8Array): PushProto {
  const push = new PushProto();
  const reader = new ProtoReader(bytes);
  const msg = push.item;
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.wireType === 2 && tag.fieldNumber === 1) {
      msg.msgId = reader.readString();
    } else if (tag.wireType === 2 && tag.fieldNumber === 2) {
      decodeSender(new ProtoReader(reader.readBytes()), msg);
    } else if (tag.wireType === 2 && tag.fieldNumber === 4) {
      push.chatId = reader.readString();
    } else if (tag.wireType === 2 && tag.fieldNumber === 3) {
      push.recvId = reader.readString();
    } else if (tag.wireType === 0 && tag.fieldNumber === 5) {
      push.chatType = reader.readInt32();
    } else if (tag.wireType === 2 && tag.fieldNumber === 6) {
      decodeContent(new ProtoReader(reader.readBytes()), msg);
    } else if (tag.wireType === 0 && tag.fieldNumber === 7) {
      msg.contentType = reader.readInt32();
    } else if (tag.wireType === 0 && tag.fieldNumber === 8) {
      msg.sendTime = reader.readInt64();
    } else if (tag.wireType === 2 && tag.fieldNumber === 9) {
      msg.instruction = decodeInstruction(new ProtoReader(reader.readBytes()));
    } else if (tag.wireType === 0 && tag.fieldNumber === 10) {
      msg.recallTime = reader.readInt64();
    } else if (tag.wireType === 0 && tag.fieldNumber === 12) {
      msg.sequence = reader.readInt64();
    } else if (tag.wireType === 0 && tag.fieldNumber === 13) {
      msg.updateTime = reader.readInt64();
    } else if (tag.wireType === 0 && tag.fieldNumber === 14) {
      msg.editTime = reader.readInt64();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return push;
}
