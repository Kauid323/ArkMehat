import { ApiError, ApiErrorKind } from '../../network/ApiError';
import { ProtoReader } from '../ProtoReader';
import { ProtoWriter } from '../ProtoWriter';

interface ResponseHeaderData {
  code: number;
  message: string;
}

export interface ConversationListProtoRequest {
  page?: number;
  size?: number;
  hash?: string;
}

export interface ConversationProtoItem {
  chatId: string;
  chatType: number;
  conversationName: string;
  content: string;
  unreadCount: number;
  isAt: boolean;
  avatarUrl: string;
  updateTime: number;
  noNotify: boolean;
  msgTime: number;
  isVip: boolean;
  chatName: string;
  certificationLevel: number;
}

export interface ConversationListProtoResult {
  conversations: ConversationProtoItem[];
  total: number;
  hash: string;
}

function decodeResponseHeader(bytes: Uint8Array): ResponseHeaderData {
  const reader = new ProtoReader(bytes);
  let code = 0;
  let message = '';
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 0) {
      reader.readInt64();
    } else if (tag.fieldNumber === 2 && tag.wireType === 0) {
      code = reader.readInt32();
    } else if (tag.fieldNumber === 3 && tag.wireType === 2) {
      message = reader.readString();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return { code: code, message: message };
}

function decodeConversation(bytes: Uint8Array): ConversationProtoItem {
  const reader = new ProtoReader(bytes);
  let chatId = '';
  let chatType = 0;
  let conversationName = '';
  let content = '';
  let unreadCount = 0;
  let isAt = 0;
  let avatarUrl = '';
  let updateTime = 0;
  let noNotify = 0;
  let msgTime = 0;
  let isVip = 0;
  let chatName = '';
  let certificationLevel = 0;
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      chatId = reader.readString();
    } else if (tag.fieldNumber === 2 && tag.wireType === 0) {
      chatType = reader.readInt32();
    } else if (tag.fieldNumber === 3 && tag.wireType === 2) {
      conversationName = reader.readString();
    } else if (tag.fieldNumber === 4 && tag.wireType === 2) {
      content = reader.readString();
    } else if (tag.fieldNumber === 6 && tag.wireType === 0) {
      unreadCount = reader.readInt64();
    } else if (tag.fieldNumber === 7 && tag.wireType === 0) {
      isAt = reader.readInt64();
    } else if (tag.fieldNumber === 9 && tag.wireType === 2) {
      avatarUrl = reader.readString();
    } else if (tag.fieldNumber === 10 && tag.wireType === 0) {
      updateTime = reader.readInt64();
    } else if (tag.fieldNumber === 11 && tag.wireType === 0) {
      noNotify = reader.readInt64();
    } else if (tag.fieldNumber === 12 && tag.wireType === 0) {
      msgTime = reader.readInt64();
    } else if (tag.fieldNumber === 13 && tag.wireType === 0) {
      isVip = reader.readInt64();
    } else if (tag.fieldNumber === 15 && tag.wireType === 2) {
      chatName = reader.readString();
    } else if (tag.fieldNumber === 16 && tag.wireType === 0) {
      certificationLevel = reader.readInt64();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  return {
    chatId: chatId,
    chatType: chatType,
    conversationName: conversationName,
    content: content,
    unreadCount: unreadCount,
    isAt: isAt !== 0,
    avatarUrl: avatarUrl,
    updateTime: updateTime,
    msgTime: msgTime,
    noNotify: noNotify !== 0,
    isVip: isVip !== 0,
    chatName: chatName,
    certificationLevel: certificationLevel
  };
}

function businessError(code: number, message: string): ApiError {
  if (code === 2) {
    return new ApiError(ApiErrorKind.Auth, message.length > 0 ? message : '登录已失效', 0, code);
  }
  return new ApiError(ApiErrorKind.Business, message.length > 0 ? message : `云湖业务错误（${code}）`, 0, code);
}

export function encodeConversationListRequest(request: ConversationListProtoRequest): Uint8Array {
  const writer = new ProtoWriter();
  if (request.size !== undefined || request.page !== undefined) {
    const pagination = new ProtoWriter();
    if (request.size !== undefined) {
      pagination.writeInt32(1, request.size);
    }
    if (request.page !== undefined) {
      pagination.writeInt32(2, request.page);
    }
    writer.writeMessage(2, pagination.toBytes());
  }
  if (request.hash !== undefined && request.hash.length > 0) {
    writer.writeString(3, request.hash);
  }
  return writer.toBytes();
}

export function decodeConversationListResponse(bytes: Uint8Array): ConversationListProtoResult {
  const reader = new ProtoReader(bytes);
  const conversations: ConversationProtoItem[] = [];
  let total = 0;
  let hash = '';
  let headerCode = 0;
  let headerMessage = '';
  let hasHeader = false;
  while (!reader.isEnd()) {
    const tag = reader.readTag();
    if (tag.fieldNumber === 1 && tag.wireType === 2) {
      const header = decodeResponseHeader(reader.readBytes());
      headerCode = header.code;
      headerMessage = header.message;
      hasHeader = true;
    } else if (tag.fieldNumber === 2 && tag.wireType === 2) {
      conversations.push(decodeConversation(reader.readBytes()));
    } else if (tag.fieldNumber === 3 && tag.wireType === 0) {
      total = reader.readInt64();
    } else if (tag.fieldNumber === 4 && tag.wireType === 2) {
      hash = reader.readString();
    } else {
      reader.skipField(tag.wireType);
    }
  }
  if (!hasHeader) {
    throw new ApiError(ApiErrorKind.Decode, '响应缺少状态头');
  }
  if (headerCode !== 1) {
    throw businessError(headerCode, headerMessage);
  }
  return { conversations: conversations, total: total, hash: hash };
}
