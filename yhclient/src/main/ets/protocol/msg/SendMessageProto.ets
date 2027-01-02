import { encode, response } from '../Codec';
import type { MessageContent } from './MessageContent';
import type { SentAttachment } from '../../api/qiniu/UploadObject';

export interface OutgoingMessage {
  msgId: string;
  chatId: string;
  chatType: number;
  text: string;
  attachment?: SentAttachment;
  instructionId?: number;
  parentId?: string;
  contentType?: number;
  content?: MessageContent;
}

export function encodeMessage(request: OutgoingMessage): Uint8Array {
  const attachment = request.attachment;
  const content: MessageContent = { ...request.content };
  if (!attachment) {
    if (request.content?.text === undefined && (request.text || !request.content)) {
      content.text = request.text;
    }
  } else if (attachment.type === 2) {
    content.imageName = attachment.key;
    content.fileSize = attachment.size;
    content.imageWidth = attachment.width;
    content.imageHeight = attachment.height;
  } else if (attachment.type === 4) {
    content.fileName = attachment.name;
    content.fileUrl = attachment.key;
    content.fileSize = attachment.size;
  } else if (attachment.type === 11) {
    content.audioUrl = attachment.key;
    if (attachment.duration !== undefined) {
      content.audioDuration = attachment.duration;
    }
  } else {
    content.videoUrl = attachment.key;
    if (attachment.duration !== undefined) {
      content.videoDuration = attachment.duration;
    }
  }
  const fields: OutgoingMessage = {
    msgId: request.msgId, chatId: request.chatId, chatType: request.chatType,
    contentType: attachment?.type ?? request.contentType ?? 1,
    text: request.text, content: content, parentId: request.parentId || undefined,
    instructionId: request.instructionId, attachment: attachment
  };
  return encode('Send', fields);
}

interface Sequence {
  sequence: number;
}

export function decodeSequence(bytes: Uint8Array): number {
  return response<Sequence>('Sequence', bytes).sequence;
}
