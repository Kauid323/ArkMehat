import { encode, decode } from '../Codec';
import type { ChatMessage } from '../../api/v1/msg/ListMessage';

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

export interface PushWire extends ChatMessage {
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

export function decodePush(bytes: Uint8Array): PushWire {
  return decode<PushWire>('Push', bytes);
}
