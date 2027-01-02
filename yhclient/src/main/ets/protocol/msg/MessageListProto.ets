import { encode, decode, response } from '../Codec';
import type { MessageContent } from './MessageContent';

export class MessageTagGroup {
  id: number = 0;
  groupId: string = '';
  tag: string = '';
  color: string = '';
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

export class MessageInstruction {
  id: number = 0;
  name: string = '';
  desc: string = '';
  instructionType: number = 0;
}

export class MessageFileDownloadRecord {
  deviceId: string = '';
  downloadPath: string = '';
  createTime: number = 0;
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

export interface MessagePage {
  items: MessageProto[];
  total?: number;
}

export class PushProto {
  chatId: string = '';
  recvId: string = '';
  chatType: number = 0;
  item: MessageProto;

  constructor(item: MessageProto) {
    this.item = item;
  }
}

interface PushWire extends MessageProto {
  chatId: string;
  chatType: number;
  recvId: string;
}

interface ListWire {
  size: number;
  chatType: number;
  chatId: string;
  previous?: string;
  sequence?: number;
  beforeSize?: number;
  afterSize?: number;
  msgId?: string;
}

export function encodeList(size: number, previous: string, chatType: number, chatId: string): Uint8Array {
  const fields: ListWire = {
    size: size, previous: previous || undefined, chatType: chatType, chatId: chatId
  };
  return encode('ListRequest', fields);
}

export function encodeBySeq(chatType: number, chatId: string, size: number, sequence?: number,
  beforeSize?: number, afterSize?: number, msgId?: string): Uint8Array {
  const fields: ListWire = {
    chatType: chatType, chatId: chatId, size: size, sequence: sequence,
    beforeSize: beforeSize, afterSize: afterSize, msgId: msgId
  };
  return encode('BySeq', fields);
}

// Keep the flattened view used by the message store alongside the full content.
function project(msg: MessageProto): void {
  const sender = msg.sender;
  msg.senderId = sender?.senderId ?? '';
  msg.senderType = sender?.senderType ?? 0;
  msg.nickname = sender?.senderNickname ?? '';
  msg.avatarUrl = sender?.senderAvatarUrl ?? '';
  msg.instruction = msg.instructionInfo?.name ?? '';
  const content: MessageContent = msg.content ?? {};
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

export function decodeList(bytes: Uint8Array): MessagePage {
  const page = response<MessagePage>('Messages', bytes);
  for (const item of page.items) {
    project(item);
  }
  return page;
}

export function decodePush(bytes: Uint8Array): PushProto {
  const item = decode<PushWire>('Push', bytes);
  item.position = '';
  project(item);
  const push = new PushProto(item);
  push.chatId = item.chatId;
  push.chatType = item.chatType;
  push.recvId = item.recvId;
  return push;
}
