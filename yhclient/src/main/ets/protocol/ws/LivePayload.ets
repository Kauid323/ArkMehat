import { ProtoReader } from '../ProtoReader';

export class MsgInput {
  chatId: string = '';
  input: string = '';
}

function readMsgInput(bytes: Uint8Array): MsgInput {
  const reader = new ProtoReader(bytes);
  const value = new MsgInput();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      value.chatId = reader.readString();
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.input = reader.readString();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return value;
}

export class LiveMessage {
  roomId: string = '';
  userId: string = '';
  chatId: string = '';
  chatType: number = 0;
  typ: string = '';
  data: string = '';
}

function readLiveMessage(bytes: Uint8Array): LiveMessage {
  const reader = new ProtoReader(bytes);
  const value = new LiveMessage();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      value.roomId = reader.readString();
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.userId = reader.readString();
    } else if (tag.fieldNumber === 3 && tag.wireType === 2) {
      value.chatId = reader.readString();
    } else if (tag.fieldNumber === 4 && tag.wireType === 0) {
      value.chatType = reader.readInt32();
    } else if (tag.fieldNumber === 5 && tag.wireType === 2) {
      value.typ = reader.readString();
    } else if (tag.fieldNumber === 6 && tag.wireType === 2) {
      value.data = reader.readString();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return value;
}

export class BotBoardMessage {
  botId: string = '';
  chatId: string = '';
  chatType: number = 0;
  content: string = '';
  contentType: number = 0;
  sendTime: number = 0;
  botNickname: string = '';
}

function readBotBoardMessage(bytes: Uint8Array): BotBoardMessage {
  const reader = new ProtoReader(bytes);
  const value = new BotBoardMessage();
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

export class FileSend {
  userId: string = '';
  chatId: string = '';
  chatType: number = 0;
  typ: string = '';
  data: string = '';
  sendDid: string = '';
  sessionId: string = '';
}

function readFileSend(bytes: Uint8Array): FileSend {
  const reader = new ProtoReader(bytes);
  const value = new FileSend();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      value.userId = reader.readString();
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.chatId = reader.readString();
    } else if (tag.fieldNumber === 3 && tag.wireType === 0) {
      value.chatType = reader.readInt32();
    } else if (tag.fieldNumber === 4 && tag.wireType === 2) {
      value.typ = reader.readString();
    } else if (tag.fieldNumber === 5 && tag.wireType === 2) {
      value.data = reader.readString();
    } else if (tag.fieldNumber === 6 && tag.wireType === 2) {
      value.sendDid = reader.readString();
    } else if (tag.fieldNumber === 7 && tag.wireType === 2) {
      value.sessionId = reader.readString();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return value;
}

export class RiskWarningMessage {
  chatId: string = '';
  chatType: number = 0;
  content: string = '';
}

function readRiskWarningMessage(bytes: Uint8Array): RiskWarningMessage {
  const reader = new ProtoReader(bytes);
  const value = new RiskWarningMessage();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      value.chatId = reader.readString();
    } else if (tag.fieldNumber === 2 && tag.wireType === 0) {
      value.chatType = reader.readInt32();
    } else if (tag.fieldNumber === 3 && tag.wireType === 2) {
      value.content = reader.readString();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return value;
}

export class LiveInviteMessage {
  roomId: string = '';
  userId: string = '';
  chatId: string = '';
  chatType: number = 0;
  typ: string = '';
  token: string = '';
  avatarUrl: string = '';
  nickname: string = '';
}

function readLiveInviteMessage(bytes: Uint8Array): LiveInviteMessage {
  const reader = new ProtoReader(bytes);
  const value = new LiveInviteMessage();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      value.roomId = reader.readString();
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.userId = reader.readString();
    } else if (tag.fieldNumber === 3 && tag.wireType === 2) {
      value.chatId = reader.readString();
    } else if (tag.fieldNumber === 4 && tag.wireType === 0) {
      value.chatType = reader.readInt32();
    } else if (tag.fieldNumber === 5 && tag.wireType === 2) {
      value.typ = reader.readString();
    } else if (tag.fieldNumber === 6 && tag.wireType === 2) {
      value.token = reader.readString();
    } else if (tag.fieldNumber === 7 && tag.wireType === 2) {
      value.avatarUrl = reader.readString();
    } else if (tag.fieldNumber === 8 && tag.wireType === 2) {
      value.nickname = reader.readString();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return value;
}

export class CommonMessage {
  userId: string = '';
  otherId: string = '';
  info: string = '';
  typ: string = '';
}

function readCommonMessage(bytes: Uint8Array): CommonMessage {
  const reader = new ProtoReader(bytes);
  const value = new CommonMessage();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      value.userId = reader.readString();
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      value.otherId = reader.readString();
    } else if (tag.fieldNumber === 3 && tag.wireType === 2) {
      value.info = reader.readString();
    } else if (tag.fieldNumber === 4 && tag.wireType === 2) {
      value.typ = reader.readString();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return value;
}

export class UpdateChatName {
  chatId: string = '';
  chatType: number = 0;
  name: string = '';
}

function readUpdateChatName(bytes: Uint8Array): UpdateChatName {
  const reader = new ProtoReader(bytes);
  const value = new UpdateChatName();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      value.chatId = reader.readString();
    } else if (tag.fieldNumber === 2 && tag.wireType === 0) {
      value.chatType = reader.readInt32();
    } else if (tag.fieldNumber === 3 && tag.wireType === 2) {
      value.name = reader.readString();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return value;
}

export class UpdateChatAvatar {
  chatId: string = '';
  chatType: number = 0;
  avatarUrl: string = '';
}

function readUpdateChatAvatar(bytes: Uint8Array): UpdateChatAvatar {
  const reader = new ProtoReader(bytes);
  const value = new UpdateChatAvatar();
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      value.chatId = reader.readString();
    } else if (tag.fieldNumber === 2 && tag.wireType === 0) {
      value.chatType = reader.readInt32();
    } else if (tag.fieldNumber === 3 && tag.wireType === 2) {
      value.avatarUrl = reader.readString();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return value;
}

export type LivePayload = MsgInput | LiveMessage | BotBoardMessage | FileSend | RiskWarningMessage | LiveInviteMessage | CommonMessage | UpdateChatName | UpdateChatAvatar;

export function readLivePayload(command: string, bytes: Uint8Array): LivePayload | undefined {
  if (command.startsWith('live_')) {
    return readLiveMessage(bytes);
  }
  switch (command) {
    case 'draft_input':
      return readMsgInput(bytes);
    case 'bot_board_message':
    case 'bot_board_message_dismiss':
      return readBotBoardMessage(bytes);
    case 'file_send_message':
      return readFileSend(bytes);
    case 'risk_warning':
      return readRiskWarningMessage(bytes);
    case 'group_live_invite_add':
      return readLiveInviteMessage(bytes);
    case 'new':
    case 'bye':
    case 'offer':
    case 'answer':
    case 'candidate':
    case 'leave':
    case 'keepalive':
      return readCommonMessage(bytes);
    case 'updateChatName':
      return readUpdateChatName(bytes);
    case 'updateChatAvatar':
      return readUpdateChatAvatar(bytes);
    default:
      return undefined;
  }
}
