import { decode } from '../Codec';
export class MsgInput {
  chatId: string = '';
  input: string = '';
}

export class LiveMessage {
  roomId: string = '';
  userId: string = '';
  chatId: string = '';
  chatType: number = 0;
  typ: string = '';
  data: string = '';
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

export class FileSend {
  userId: string = '';
  chatId: string = '';
  chatType: number = 0;
  typ: string = '';
  data: string = '';
  sendDid: string = '';
  sessionId: string = '';
}

export class RiskWarningMessage {
  chatId: string = '';
  chatType: number = 0;
  content: string = '';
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

export class CommonMessage {
  userId: string = '';
  otherId: string = '';
  info: string = '';
  typ: string = '';
}

export class UpdateChatName {
  chatId: string = '';
  chatType: number = 0;
  name: string = '';
}

export class UpdateChatAvatar {
  chatId: string = '';
  chatType: number = 0;
  avatarUrl: string = '';
}

export type LivePayload = MsgInput | LiveMessage | BotBoardMessage | FileSend | RiskWarningMessage | LiveInviteMessage | CommonMessage | UpdateChatName | UpdateChatAvatar;

export function readLivePayload(command: string, bytes: Uint8Array): LivePayload | undefined {
  if (command.startsWith('live_')) {
    return decode<LiveMessage>('LiveMessage', bytes, new LiveMessage());
  }
  switch (command) {
    case 'draft_input':
      return decode<MsgInput>('MsgInput', bytes, new MsgInput());
    case 'bot_board_message':
    case 'bot_board_message_dismiss':
      return decode<BotBoardMessage>('BotBoardMessage', bytes, new BotBoardMessage());
    case 'file_send_message':
      return decode<FileSend>('FileSend', bytes, new FileSend());
    case 'risk_warning':
      return decode<RiskWarningMessage>('RiskWarningMessage', bytes, new RiskWarningMessage());
    case 'group_live_invite_add':
      return decode<LiveInviteMessage>('LiveInviteMessage', bytes, new LiveInviteMessage());
    case 'new':
    case 'bye':
    case 'offer':
    case 'answer':
    case 'candidate':
    case 'leave':
    case 'keepalive':
      return decode<CommonMessage>('CommonMessage', bytes, new CommonMessage());
    case 'updateChatName':
      return decode<UpdateChatName>('UpdateChatName', bytes, new UpdateChatName());
    case 'updateChatAvatar':
      return decode<UpdateChatAvatar>('UpdateChatAvatar', bytes, new UpdateChatAvatar());
    default:
      return undefined;
  }
}
