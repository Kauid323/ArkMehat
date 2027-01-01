import type { MessageContent } from '../../../protocol/msg/MessageContent';
import { HostConfig } from '../../../network/HostConfig';
import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { decodeList, encodeList } from '../../../protocol/msg/MessageListProto';
import type { MessageProto, MessageSender, MessageInstruction, MessageFileDownloadRecord } from '../../../protocol/msg/MessageListProto';

export interface ListMessageRequest {
  chatId: string;
  chatType: number;
  size?: number;
  previousMsgId?: string;
}

export interface ChatMessage {
  parentId?: string;
  sender?: MessageSender;
  instructionInfo?: MessageInstruction;
  fileDownloadRecord?: MessageFileDownloadRecord;
  content?: MessageContent;
  msgId: string;
  sequence: number;
  senderId: string;
  senderType: number;
  nickname: string;
  avatarUrl: string;
  position: string;
  contentType: number;
  imageUrl?: string;
  imageWidth?: number;
  imageHeight?: number;
  text: string;
  quote: string;
  sendTime: number;
  updateTime: number;
  edited: boolean;
  recalled: boolean;
}

export interface ListMessageResult {
  messages: ChatMessage[];
  total?: number;
}

function displayText(msg: MessageProto): string {
  if (msg.recallTime > 0) {
    return '撤回了一条消息';
  }
  switch (msg.contentType) {
    case 2: return '[图片]';
    case 4: return ('[文件] ' + msg.fileName).trim();
    case 5: return '[表单]';
    case 6: return ('[文章] ' + msg.postTitle).trim();
    case 7: return '[表情]';
    case 9: return msg.tip || msg.text || '[提示]';
    case 10: return '[视频]';
    case 11: return msg.duration ? `[语音] ${msg.duration} 秒` : '[语音]';
    case 12: return msg.tip || '[视频通话]';
    case 13: return msg.tip || '[语音通话]';
    default: return (msg.instruction ? '/' + msg.instruction + ' ' : '') + (msg.text || msg.tip || (!msg.instruction ? '[暂不支持的消息]' : ''));
  }
}

export function mapMessage(msg: MessageProto): ChatMessage {
  const imageUrl = (msg.contentType === 2 || msg.contentType === 7) && !msg.recallTime ?
    HostConfig.messageImageUrl(msg.imageUrl) || HostConfig.messageImageUrl(msg.imageName) : '';
  return {
    sender: msg.sender, parentId: msg.recallTime ? undefined : msg.parentId,
    instructionInfo: msg.recallTime ? undefined : msg.instructionInfo,
    fileDownloadRecord: msg.recallTime ? undefined : msg.fileDownloadRecord,
    content: msg.recallTime ? undefined : msg.content,
    imageUrl: imageUrl, imageWidth: msg.imageWidth, imageHeight: msg.imageHeight,
    msgId: msg.msgId, sequence: msg.sequence, senderId: msg.senderId, senderType: msg.senderType,
    nickname: msg.nickname || msg.senderId, avatarUrl: msg.avatarUrl, position: msg.position,
    contentType: msg.contentType, text: displayText(msg), quote: msg.recallTime ? '' : msg.quote,
    sendTime: msg.sendTime, updateTime: Math.max(msg.updateTime, msg.editTime, msg.recallTime),
    edited: msg.editTime > 0, recalled: msg.recallTime > 0
  };
}

export function mapMessages(bytes: Uint8Array): ListMessageResult {
  const messages: ChatMessage[] = [];
  const page = decodeList(bytes);
  for (const msg of page.items) {
    if (!msg.msgId && !msg.sequence) {
      continue;
    }
    messages.push(mapMessage(msg));
  }
  return { messages: messages, total: page.total };
}

export class ListMessage extends ProtoEndpoint<ListMessageRequest, ListMessageResult> {
  readonly path: string = '/v1/msg/list-message';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: ListMessageRequest): Uint8Array {
    return encodeList(request.size ?? 30, request.previousMsgId ?? '', request.chatType, request.chatId);
  }

  decodeProto(bytes: Uint8Array): ListMessageResult {
    return mapMessages(bytes);
  }
}
