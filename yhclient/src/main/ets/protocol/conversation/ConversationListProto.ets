import { encode, response } from '../Codec';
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

interface ConversationWire {
  pagination?: ConversationListProtoRequest;
  hash?: string;
}

export function encodeConversationListRequest(request: ConversationListProtoRequest): Uint8Array {
  const fields: ConversationWire = {
    pagination: request.size !== undefined || request.page !== undefined ? request : undefined,
    hash: request.hash || undefined
  };
  return encode('ConversationRequest', fields);
}

export function decodeConversationListResponse(bytes: Uint8Array): ConversationListProtoResult {
  return response<ConversationListProtoResult>('Conversations', bytes);
}
