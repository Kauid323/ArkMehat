import { decode } from '../Codec';
import { CommonMessage, MsgInput, readLivePayload } from './LivePayload';
import type { LivePayload } from './LivePayload';
import { util } from '@kit.ArkTS';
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

interface SocketMeta {
  command: string;
}

interface SocketBody {
  payload: Uint8Array;
}

interface SocketEnvelope {
  meta?: SocketMeta;
  body?: SocketBody;
}

export function decodeSocket(bytes: Uint8Array): SocketPacket {
  const packet = new SocketPacket();
  const envelope = decode<SocketEnvelope>('Envelope', bytes);
  packet.command = envelope.meta?.command ?? '';
  const payload = envelope.body?.payload ?? new Uint8Array(0);
  switch (packet.command) {
    case 'stream_message':
      const stream = decode<SocketPacket>('Stream', payload);
      packet.msgId = stream.msgId;
      packet.recvId = stream.recvId;
      packet.chatId = stream.chatId;
      packet.delta = stream.delta;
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
