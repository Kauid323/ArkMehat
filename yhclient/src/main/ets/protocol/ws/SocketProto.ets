import { CommonMessage, MsgInput, readLivePayload } from './LivePayload';
import type { LivePayload } from './LivePayload';
import { util } from '@kit.ArkTS';
import { decodeUtf8 } from '../Utf8';
import { ProtoReader } from '../ProtoReader';
import { decodePush } from '../msg/MessageListProto';
import type { MessageProto } from '../msg/MessageListProto';

interface LoginData {
  userId: string;
  token: string;
  platform: string;
  deviceId: string;
}

interface DraftData {
  chatId: string;
  input: string;
  deviceId: string;
}

interface Command {
  seq: string;
  cmd: string;
  data: LoginData | DraftData | Record<string, string>;
}

export function loginPacket(userId: string, token: string, deviceId: string): string {
  // Platform names are case-sensitive; harmonyos isn't in the WS allowlist.
  const data: LoginData = { userId: userId, token: token, platform: 'Web', deviceId: deviceId };
  const login: Command = { seq: util.generateRandomUUID().replace(/-/g, ''), cmd: 'login', data: data };
  return JSON.stringify(login);
}

export function heartbeatPacket(): string {
  const heartbeat: Command = { seq: util.generateRandomUUID().replace(/-/g, ''), cmd: 'heartbeat', data: {} };
  return JSON.stringify(heartbeat);
}

export function draftPacket(chatId: string, input: string, deviceId: string): string {
  const data: DraftData = { chatId: chatId, input: input, deviceId: deviceId };
  const command: Command = { seq: util.generateRandomUUID().replace(/-/g, ''), cmd: 'inputInfo', data: data };
  return JSON.stringify(command);
}

export class SocketPacket {
  payload?: LivePayload;
  command: string = '';
  chatId: string = '';
  recvId: string = '';
  chatType: number = 0;
  msgId: string = '';
  delta: string = '';
  message?: MessageProto;
}

// Both WSHeader.cmd and google.protobuf.Any.value are length-delimited field 2.
function secondField(bytes: Uint8Array): Uint8Array {
  const reader = new ProtoReader(bytes);
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 2 && tag.wireType === 2) {
      return reader.readBytes();
    }
    reader.skipField(tag.wireType);
  }
  return new Uint8Array(0);
}

function decodeStream(bytes: Uint8Array, packet: SocketPacket): void {
  const reader = new ProtoReader(bytes);
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.wireType === 2 && tag.fieldNumber === 1) {
      packet.msgId = reader.readString();
    } else if (tag.wireType === 2 && tag.fieldNumber === 3) {
      packet.chatId = reader.readString();
    } else if (tag.wireType === 2 && tag.fieldNumber === 2) {
      packet.recvId = reader.readString();
    } else if (tag.wireType === 2 && tag.fieldNumber === 4) {
      packet.delta = reader.readString();
    } else {
      reader.skipField(tag.wireType);
    }
  }
}

export function decodeSocket(bytes: Uint8Array): SocketPacket {
  const packet = new SocketPacket();
  const reader = new ProtoReader(bytes);
  let payload: Uint8Array = new Uint8Array(0);
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.wireType === 2 && tag.fieldNumber === 1) {
      packet.command = decodeUtf8(secondField(reader.readBytes()));
    } else if (tag.wireType === 2 && tag.fieldNumber === 2) {
      payload = secondField(reader.readBytes());
    } else {
      reader.skipField(tag.wireType);
    }
  }
  switch (packet.command) {
    case 'stream_message':
      decodeStream(payload, packet);
      break;
    case 'push_message':
    case 'edit_message':
    case 'blocked_message':
    case 'recall_message':
      const push = decodePush(payload);
      packet.chatId = push.chatId;
      packet.recvId = push.recvId;
      packet.chatType = push.chatType;
      packet.msgId = push.item.msgId;
      packet.message = push.item;
      break;
    default:
      packet.payload = readLivePayload(packet.command, payload);
      if (packet.payload && !(packet.payload instanceof CommonMessage)) {
        packet.chatId = packet.payload.chatId;
        if (!(packet.payload instanceof MsgInput)) {
          packet.chatType = packet.payload.chatType;
        }
      }
  }
  return packet;
}
