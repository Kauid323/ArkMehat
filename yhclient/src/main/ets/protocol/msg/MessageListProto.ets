import { readContent } from './MessageContent';
import type { MessageContent } from './MessageContent';
import { ProtoReader } from '../ProtoReader';
import { ProtoWriter } from '../ProtoWriter';
import { checkResponseHeader, decodeResponseHeader } from '../ResponseHeader';
import type { ResponseHeaderData } from '../ResponseHeader';

export class MessageTagGroup {
  id: number = 0;
  groupId: string = '';
  tag: string = '';
  color: string = '';
}

function readMessageTagGroup(bytes: Uint8Array): MessageTagGroup {
  const reader = new ProtoReader(bytes);
  const value = new MessageTagGroup();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 0) {
      value.id = reader.readInt64();
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.groupId = reader.readString();
    } else if (tag.fieldNumber === 3 && tag.wireType === 2) {
      value.tag = reader.readString();
    } else if (tag.fieldNumber === 4 && tag.wireType === 2) {
      value.color = reader.readString();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return value;
}

export class MessageSender {
  senderId: string = '';
  senderType: number = 0;
  senderNickname: string = '';
  senderAvatarUrl: string = '';
  isVip: number = 0;
  tags: string[] = [];
  tagGroups: MessageTagGroup[] = [];
}

function readMessageSender(bytes: Uint8Array): MessageSender {
  const reader = new ProtoReader(bytes);
  const value = new MessageSender();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      value.senderId = reader.readString();
    } else if (tag.fieldNumber === 2 && tag.wireType === 0) {
      value.senderType = reader.readInt32();
    } else if (tag.fieldNumber === 3 && tag.wireType === 2) {
      value.senderNickname = reader.readString();
    } else if (tag.fieldNumber === 4 && tag.wireType === 2) {
      value.senderAvatarUrl = reader.readString();
    } else if (tag.fieldNumber === 5 && tag.wireType === 0) {
      value.isVip = reader.readInt64();
    } else if (tag.fieldNumber === 6 && tag.wireType === 2) {
      value.tags.push(reader.readString());
    } else if (tag.fieldNumber === 7 && tag.wireType === 2) {
      value.tagGroups.push(readMessageTagGroup(reader.readBytes()));
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return value;
}

export class MessageInstruction {
  id: number = 0;
  name: string = '';
  desc: string = '';
  instructionType: number = 0;
}

function readMessageInstruction(bytes: Uint8Array): MessageInstruction {
  const reader = new ProtoReader(bytes);
  const value = new MessageInstruction();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 0) {
      value.id = reader.readInt64();
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.name = reader.readString();
    } else if (tag.fieldNumber === 3 && tag.wireType === 2) {
      value.desc = reader.readString();
    } else if (tag.fieldNumber === 4 && tag.wireType === 0) {
      value.instructionType = reader.readInt32();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return value;
}

export class MessageFileDownloadRecord {
  deviceId: string = '';
  downloadPath: string = '';
  createTime: number = 0;
}

function readMessageFileDownloadRecord(bytes: Uint8Array): MessageFileDownloadRecord {
  const reader = new ProtoReader(bytes);
  const value = new MessageFileDownloadRecord();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      value.deviceId = reader.readString();
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.downloadPath = reader.readString();
    } else if (tag.fieldNumber === 3 && tag.wireType === 0) {
      value.createTime = reader.readInt64();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return value;
}

export interface MessageProto {
  parentId?: string;
  sender?: MessageSender;
  instructionInfo?: MessageInstruction;
  fileDownloadRecord?: MessageFileDownloadRecord;
  content?: MessageContent;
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

export function encodeBySeq(chatType: number, chatId: string, size: number, sequence?: number,
  beforeSize?: number, afterSize?: number, msgId?: string): Uint8Array {
  const writer = new ProtoWriter();
  writer.writeInt32(2, size);
  if (sequence !== undefined) {
    writer.writeInt32(3, sequence);
  }
  writer.writeInt32(4, chatType);
  writer.writeString(5, chatId);
  if (beforeSize !== undefined) {
    writer.writeInt32(6, beforeSize);
  }
  if (afterSize !== undefined) {
    writer.writeInt32(7, afterSize);
  }
  if (msgId !== undefined) {
    writer.writeString(8, msgId);
  }
  return writer.toBytes();
}

function decodeSender(bytes: Uint8Array, msg: MessageProto): void {
  const sender = readMessageSender(bytes);
  msg.sender = sender;
  msg.senderId = sender.senderId;
  msg.senderType = sender.senderType;
  msg.nickname = sender.senderNickname;
  msg.avatarUrl = sender.senderAvatarUrl;
}

function decodeContent(reader: ProtoReader, msg: MessageProto): void {
  const content = readContent(reader);
  msg.content = content;
  msg.text = content.text ?? '';
  msg.imageUrl = content.imageUrl ?? '';
  msg.imageName = content.imageName ?? '';
  msg.imageWidth = content.imageWidth ?? 0;
  msg.imageHeight = content.imageHeight ?? 0;
  msg.fileName = content.fileName ?? '';
  msg.quote = content.parent ?? '';
  msg.postTitle = content.postTitle ?? '';
  msg.duration = content.audioDuration ?? 0;
  msg.tip = content.tip || content.liveStatusText || '';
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
      decodeSender(reader.readBytes(), msg);
    } else if (tag.wireType === 2 && tag.fieldNumber === 3) {
      msg.position = reader.readString();
    } else if (tag.wireType === 0 && tag.fieldNumber === 4) {
      msg.contentType = reader.readInt32();
    } else if (tag.wireType === 2 && tag.fieldNumber === 5) {
      decodeContent(new ProtoReader(reader.readBytes()), msg);
    } else if (tag.wireType === 0 && tag.fieldNumber === 6) {
      msg.sendTime = reader.readInt64();
    } else if (tag.wireType === 2 && tag.fieldNumber === 7) {
      msg.instructionInfo = readMessageInstruction(reader.readBytes());
      msg.instruction = msg.instructionInfo.name;
    } else if (tag.wireType === 0 && tag.fieldNumber === 8) {
      msg.recallTime = reader.readInt64();
    } else if (tag.wireType === 2 && tag.fieldNumber === 9) {
      msg.parentId = reader.readString();
    } else if (tag.wireType === 2 && tag.fieldNumber === 13) {
      msg.fileDownloadRecord = readMessageFileDownloadRecord(reader.readBytes());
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

export interface MessagePage {
  items: MessageProto[];
  total?: number;
}

export function decodeList(bytes: Uint8Array): MessagePage {
  let total: number | undefined = undefined;
  const reader = new ProtoReader(bytes);
  let header: ResponseHeaderData | undefined = undefined;
  const items: MessageProto[] = [];
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      header = decodeResponseHeader(reader.readBytes());
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      items.push(decodeItem(new ProtoReader(reader.readBytes())));
    } else if (tag.fieldNumber === 3 && tag.wireType === 0) {
      total = reader.readInt32();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  checkResponseHeader(header);
  return { items: items, total: total };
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
      decodeSender(reader.readBytes(), msg);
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
      msg.instructionInfo = readMessageInstruction(reader.readBytes());
      msg.instruction = msg.instructionInfo.name;
    } else if (tag.wireType === 0 && tag.fieldNumber === 10) {
      msg.recallTime = reader.readInt64();
    } else if (tag.wireType === 2 && tag.fieldNumber === 11) {
      msg.parentId = reader.readString();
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
