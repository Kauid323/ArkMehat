import { ApiError, ApiErrorKind } from '../../../network/ApiError';
import { decodeUtf8 } from '../../../protocol/Utf8';
import { ApiClient } from '../../../network/ApiClient';
import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import {
  decodeConversationListResponse,
  encodeConversationListRequest
} from '../../../protocol/conversation/ConversationListProto';
import type {
  ConversationListProtoRequest,
  ConversationProtoItem
} from '../../../protocol/conversation/ConversationListProto';

export interface ConversationListRequest {
  page?: number;
  size?: number;
  hash?: string;
}

export interface Conversation {
  chatId: string;
  chatType: number;
  name: string;
  content: string;
  unreadCount: number;
  isAt: boolean;
  avatarUrl: string;
  updateTime: number;
  msgTime: number;
  noNotify: boolean;
  isVip: boolean;
  chatName: string;
  certificationLevel: number;
}

export interface ConversationListResult {
  conversations: Conversation[];
  total: number;
  hash: string;
}

export class List extends ProtoEndpoint<ConversationListRequest, ConversationListResult> {
  readonly path: string = '/v1/conversation/list';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  constructor(client: ApiClient) {
    super(client);
  }

  encodeRequest(request: ConversationListRequest): Uint8Array {
    const protoRequest: ConversationListProtoRequest = {};
    if (request.page !== undefined) {
      protoRequest.page = request.page;
    }
    if (request.size !== undefined) {
      protoRequest.size = request.size;
    }
    if (request.hash !== undefined) {
      protoRequest.hash = request.hash;
    }
    return encodeConversationListRequest(protoRequest);
  }

  decode(bytes: Uint8Array): ConversationListResult {
    // The gateway can return a JSON error instead of a Protobuf envelope.
    if (bytes[0] === 0x7B) {
      const error = JSON.parse(decodeUtf8(bytes)) as Record<string, Object>;
      const code = error['code'];
      if (typeof code === 'number' && code !== 1) {
        const kind = code === -101 || code === 2 ? ApiErrorKind.Auth : ApiErrorKind.Business;
        throw new ApiError(kind, String(error['msg'] ?? '请求失败'), 0, code);
      }
    }
    const proto = decodeConversationListResponse(bytes);
    const conversations: Conversation[] = [];
    for (let i = 0; i < proto.conversations.length; i++) {
      conversations.push(this.mapConversation(proto.conversations[i]));
    }
    return { conversations: conversations, total: proto.total, hash: proto.hash };
  }

  private mapConversation(item: ConversationProtoItem): Conversation {
    let name = item.conversationName;
    if (name.length === 0) {
      name = item.chatName;
    }
    if (name.length === 0) {
      name = item.chatId;
    }
    return {
      chatId: item.chatId,
      chatType: item.chatType,
      name: name,
      content: item.content,
      unreadCount: item.unreadCount,
      isAt: item.isAt,
      avatarUrl: item.avatarUrl,
      updateTime: item.updateTime,
      msgTime: item.msgTime,
      noNotify: item.noNotify,
      isVip: item.isVip,
      chatName: item.chatName,
      certificationLevel: item.certificationLevel
    };
  }
}
