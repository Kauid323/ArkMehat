import type { MessageContent } from '../../../protocol/msg/MessageContent';
import { taskpool } from '@kit.ArkTS';
import { ApiError, ApiErrorKind } from '../../../network/ApiError';
import { decode, response } from '../../../protocol/Codec';
import { checkResponseHeader } from '../../../protocol/ResponseHeader';
import type { ResponseHeaderData } from '../../../protocol/ResponseHeader';
import { ProtoEndpoint } from '../../../network/ProtoEndpoint';
import { AuthPolicy, HttpMethod } from '../../../network/RequestContext';
import { encodeList } from '../../../protocol/msg/MessageListProto';
import type { MessageSender, MessageInstruction, MessageFileDownloadRecord } from '../../../protocol/msg/MessageListProto';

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

interface MessageEnvelope extends ListMessageResult {
  header?: ResponseHeaderData;
}

@Concurrent
function decodePage(bytes: Uint8Array): MessageEnvelope {
  return decode<MessageEnvelope>('Messages', bytes);
}

export abstract class MessageEndpoint<Req> extends ProtoEndpoint<Req, ListMessageResult> {
  decodeProto(bytes: Uint8Array): ListMessageResult {
    const page = response<MessageEnvelope>('Messages', bytes);
    return { messages: page.messages, total: page.total };
  }

  async decodeBatch(bytes: Uint8Array): Promise<ListMessageResult> {
    const task = new taskpool.Task(decodePage, bytes);
    task.setTransferList([bytes.buffer]);
    let page: MessageEnvelope;
    try {
      page = await taskpool.execute(task, taskpool.Priority.HIGH) as MessageEnvelope;
    } catch (error) {
      throw new ApiError(ApiErrorKind.Decode, `消息解码失败：${(error as Error).message}`);
    }
    checkResponseHeader(page.header);
    return { messages: page.messages, total: page.total };
  }
}
export class ListMessage extends MessageEndpoint<ListMessageRequest> {
  readonly path: string = '/v1/msg/list-message';
  readonly method: HttpMethod = HttpMethod.POST;
  readonly auth: AuthPolicy = AuthPolicy.Required;

  encodeRequest(request: ListMessageRequest): Uint8Array {
    return encodeList(request.size ?? 30, request.previousMsgId ?? '', request.chatType, request.chatId);
  }
}
