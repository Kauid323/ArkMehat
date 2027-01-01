import type { ChatMessage, MessageContent } from 'yhclient';
import { Sticker } from './Stickers';
import type { ChatAttachment } from './Stickers';
import type { DraftMention } from './Mentions';

@ObservedV2
export class PendingMessage {
  readonly uri: string;
  readonly row: ChatMessage;
  @Trace percent: number = -1;
  @Trace aspect: number = 1;

  constructor(uri: string, row: ChatMessage) {
    this.uri = uri;
    this.row = row;
  }
}

export enum Delivery {
  Pending, Sending, Sent, Failed, Uncertain
}

export function messageKey(item: ChatMessage): string {
  return item.msgId ? `id:${item.msgId}` : `seq:${item.sequence}`;
}

// Timestamps are only a fallback: edits and recalls must never move a message.
export function compareMessages(a: ChatMessage, b: ChatMessage): number {
  if (a.sequence && b.sequence) {
    return a.sequence - b.sequence;
  }
  return a.sendTime - b.sendTime || a.sequence - b.sequence || a.msgId.localeCompare(b.msgId);
}

function cloneMessage(item: ChatMessage): ChatMessage {
  return {
    parentId: item.parentId, sender: item.sender, instructionInfo: item.instructionInfo,
    fileDownloadRecord: item.fileDownloadRecord, content: item.content,
    msgId: item.msgId, sequence: item.sequence, senderId: item.senderId, senderType: item.senderType,
    nickname: item.nickname, avatarUrl: item.avatarUrl, position: item.position, contentType: item.contentType,
    imageUrl: item.imageUrl, imageWidth: item.imageWidth, imageHeight: item.imageHeight,
    text: item.text, quote: item.quote, sendTime: item.sendTime, updateTime: item.updateTime,
    edited: item.edited, recalled: item.recalled
  };
}

function preserveMetadata(item: ChatMessage, old: ChatMessage): void {
  if (!item.imageUrl && old.imageUrl) {
    item.imageUrl = old.imageUrl;
  }
  if (!item.imageWidth && old.imageWidth) {
    item.imageWidth = old.imageWidth;
  }
  if (!item.imageHeight && old.imageHeight) {
    item.imageHeight = old.imageHeight;
  }
  if (!item.sender && old.sender) {
    item.sender = old.sender;
  }
  if (!item.instructionInfo && old.instructionInfo) {
    item.instructionInfo = old.instructionInfo;
  }
  if (!item.content && old.content) {
    item.content = old.content;
  } else if (item.content && old.content && item.contentType === 4) {
    item.content.fileName = item.content.fileName || old.content.fileName;
    item.content.fileUrl = item.content.fileUrl || old.content.fileUrl;
    item.content.fileSize = item.content.fileSize || old.content.fileSize;
  }
  if (!item.fileDownloadRecord && old.fileDownloadRecord) {
    item.fileDownloadRecord = old.fileDownloadRecord;
  }
}

@ObservedV2
export class MessageStore {
  @Trace items: ChatMessage[] = [];
  @Trace replyTo?: ChatMessage;
  outgoingReply?: ChatMessage;
  @Trace draft: string = '';
  @Trace draftMentions: DraftMention[] = [];
  private mentionSerial: number = 0;
  outgoingMentions: DraftMention[] = [];

  nextMentionKey(): number {
    return ++this.mentionSerial;
  }

  outgoingContent(): MessageContent | undefined {
    if (!this.outgoingReply && !this.outgoingMentions.length) {
      return undefined;
    }
    const reply = this.outgoingReply;
    return { parent: reply ? reply.nickname + ': ' + reply.text : undefined,
      at: Array.from(new Set<string>(this.outgoingMentions.map(mark => mark.target.id))) };
  }
  @Trace delivery: Delivery = Delivery.Sent;
  @Trace sendError: string = '';
  @Trace hasEarlier: boolean = true;
  outgoingId: string = '';
  outgoingText: string = '';
  @Trace pendingMessage?: PendingMessage;
  @Trace outgoingAttachment?: ChatAttachment;

  onLive?: (appended: boolean) => void;
  onLocalSend?: () => void;
  onRecall?: (apply: () => void) => void;
  private blocked: Set<string> = new Set();

  find(id: string): ChatMessage | undefined {
    return id ? this.items.find(item => item.msgId !== this.pendingMessage?.row.msgId && item.msgId === id) : undefined;
  }

  patchText(id: string, text: string, recall: boolean): void {
    const old = this.find(id);
    if (!old || old.recalled) {
      return;
    }
    if (recall && this.replyTo?.msgId === id) {
      this.replyTo = undefined;
    }
    const changed = cloneMessage(old);
    changed.text = recall ? '' : text;
    changed.quote = recall ? '' : old.quote;
    changed.parentId = recall ? undefined : old.parentId;
    changed.edited = !recall;
    changed.recalled = recall;
    this.push(changed, recall ? 'recall_message' : 'edit_message');
  }

  appendStream(id: string, delta: string): void {
    const item = this.find(id);
    if (!item || item.recalled || !delta || this.blocked.has(id)) {
      return;
    }
    // Replace the row object so Repeat rebinds its text without changing the key.
    const copy = cloneMessage(item);
    copy.text = (item.text === '[暂不支持的消息]' ? '' : item.text) + delta;
    const index = this.items.indexOf(item);
    this.items[index] = copy;
    if (index === this.items.length - 1) {
      this.onLive?.(false);
    }
  }

  push(item: ChatMessage, command: string): void {
    const old = this.find(item.msgId) ?? (item.sequence ? this.items.find(row => row.sequence === item.sequence) : undefined);
    const blocked = command === 'blocked_message';
    if (blocked && item.msgId) {
      this.blocked.add(item.msgId);
    }
    if (command === 'recall_message') {
      item.recalled = true;
    }
    if (old) {
      if (old.recalled || (command === 'push_message' && !item.recalled && item.updateTime <= old.updateTime)) {
        return;
      }
      item.senderId = old.senderId || item.senderId;
      item.senderType = old.senderType || item.senderType;
      item.nickname = old.nickname || item.nickname;
      item.avatarUrl = old.avatarUrl || item.avatarUrl;
      item.position = old.position;
      item.sequence = old.sequence || item.sequence;
      item.sendTime = old.sendTime;
      if (command === 'edit_message') {
        item.edited = true;
        item.updateTime = item.updateTime || old.updateTime;
        item.quote = item.quote || old.quote;
      }
    } else if (command !== 'push_message' || item.recalled || !item.sendTime || !item.senderId) {
      // Partial patches must never create a phantom row.
      return;
    }
    this.merge([item], false, true);
  }


  beginMessage(selfId: string): void {
    const row = this.localRow(selfId, this.outgoingId, 0);
    this.pendingMessage = new PendingMessage('', row);
    this.items.push(row);
    this.onLocalSend?.();
  }

  beginMedia(selfId: string, msgId: string, uri: string, type: number, name: string): PendingMessage {
    const row = this.localRow(selfId, msgId, 0);
    row.contentType = type;
    row.text = name;
    const pending = new PendingMessage(uri, row);
    this.pendingMessage = pending;
    this.items.push(row);
    this.onLocalSend?.();
    return pending;
  }

  removePending(): void {
    const pending = this.pendingMessage;
    if (pending) {
      const index = this.items.findIndex(item => item.msgId === pending.row.msgId);
      if (index >= 0) {
        this.items.splice(index, 1);
      }
      this.pendingMessage = undefined;
    }
  }

  acceptSent(selfId: string, sequence: number): void {
    // A socket echo or a successful timeout lookup may already have published this ID.
    if (!this.outgoingId || this.find(this.outgoingId) ||
      (sequence > 0 && this.items.some(item => item.sequence === sequence))) {
      return;
    }
    this.merge([this.localRow(selfId, this.outgoingId, sequence)], false);
  }

  private localRow(selfId: string, msgId: string, sequence: number): ChatMessage {
    const id = selfId.includes('@') ? '' : selfId;
    let previous: ChatMessage | undefined = undefined;
    for (let i = this.items.length - 1; i >= 0; i--) {
      const row = this.items[i];
      if (row.senderType === 1 && row.senderId === id && row.avatarUrl) {
        previous = row;
        break;
      }
    }
    const attachment = this.outgoingAttachment;
    let content: MessageContent | undefined = this.outgoingContent();
    if (attachment instanceof Sticker) {
      content = attachment.content;
    } else if (attachment?.type === 4) {
      content = { fileName: attachment.name, fileUrl: attachment.key, fileSize: attachment.size };
    } else if (attachment?.type === 2) {
      content = { imageName: attachment.key, imageWidth: attachment.width, imageHeight: attachment.height };
    } else if (attachment?.type === 10) {
      content = { videoUrl: attachment.key, videoDuration: attachment.duration };
    } else if (attachment?.type === 11) {
      content = { audioUrl: attachment.key, audioDuration: attachment.duration };
    }
    const sent: ChatMessage = {
      msgId: msgId, sequence: sequence, senderId: id, senderType: 1,
      nickname: previous?.nickname || '我', avatarUrl: previous?.avatarUrl || '', position: 'right',
      contentType: attachment?.type ?? 1,
      text: attachment ? (attachment instanceof Sticker ? '[表情]' : attachment.type === 2 ? '[图片]' :
        attachment.type === 4 ? '[文件] ' + attachment.name : '[视频]') : this.outgoingText,
      imageUrl: attachment?.imageUrl ?? '',
      imageWidth: attachment instanceof Sticker ? 0 : attachment?.width ?? 0,
      imageHeight: attachment instanceof Sticker ? 0 : attachment?.height ?? 0,
      parentId: this.outgoingReply?.msgId,
      quote: this.outgoingReply ? this.outgoingReply.nickname + ': ' + this.outgoingReply.text : '', sendTime: this.pendingMessage?.row.sendTime ?? Date.now(), updateTime: 0,
      edited: false, recalled: false, content: content
    };
    return sent;
  }

  cursor(): string {
    return this.items.find((item: ChatMessage) => item.msgId !== this.pendingMessage?.row.msgId && !!item.msgId)?.msgId ?? '';
  }

  // The server can return either order, overlap a previous page, or repeat it entirely.
  merge(page: ChatMessage[], earlier: boolean, live: boolean = false): void {
    const previous = this.items[this.items.length - 1];
    const cursor = this.cursor();
    const byId = new Map<string, ChatMessage>();
    const bySeq = new Map<number, ChatMessage>();
    const add = (item: ChatMessage): void => {
      if (item.sequence) {
        bySeq.set(item.sequence, item);
      }
      byId.set(messageKey(item), item);
    };
    for (const item of this.items) {
      add(item);
    }
    for (const item of page) {
      const old = byId.get(messageKey(item)) ?? (item.sequence ? bySeq.get(item.sequence) : undefined);
      if (this.blocked.has(item.msgId)) {
        item.imageUrl = '';
        item.text = '该消息已被屏蔽';
        item.quote = '';
        item.position = 'center';
      }
      if (old && old.msgId === this.pendingMessage?.row.msgId) {
        this.pendingMessage = undefined;
      } else if (old) {
        if (old.recalled || (!item.recalled && !this.blocked.has(item.msgId) &&
          (old.updateTime > item.updateTime || (old.edited && !item.edited)))) {
          continue;
        }
        byId.delete(messageKey(old));
        if (old.sequence) {
          bySeq.delete(old.sequence);
        }
        item.msgId = item.msgId || old.msgId;
        item.sequence = item.sequence || old.sequence;
        item.sendTime = item.sendTime || old.sendTime;
        if (item.senderId === old.senderId) {
          item.avatarUrl = item.avatarUrl || old.avatarUrl;
          item.nickname = item.nickname || old.nickname;
        }
        preserveMetadata(item, old);
      }
      add(item);
    }
    if (this.delivery !== Delivery.Sending && this.outgoingId && !this.pendingMessage && byId.has(`id:${this.outgoingId}`)) {
      this.confirm();
    }
    // A disjoint older page only needs a page-sized sort and one observable mutation.
    if (earlier && this.items.length && byId.size === this.items.length + page.length &&
      page.every((item: ChatMessage) => compareMessages(item, this.items[0]) < 0)) {
      const prefix = page.slice().sort(compareMessages);
      const firstOlder = prefix.find((item: ChatMessage) => !!item.msgId);
      this.hasEarlier = !!firstOlder && firstOlder.msgId !== cursor;
      if (prefix.length) {
        this.items.splice(0, 0, ...prefix);
      }
      return;
    }
    const merged = Array.from(byId.values()).sort(compareMessages);
    const first = merged.find((item: ChatMessage) => !!item.msgId);
    if (earlier || !this.items.length) {
      this.hasEarlier = !!first && (!earlier || first.msgId !== cursor);
    }
    // Preserve Repeat's visible anchor for socket appends and their subsequent HTTP reconciliation.
    const offset = earlier && this.items.length ?
      merged.findIndex((item: ChatMessage) => messageKey(item) === messageKey(this.items[0])) : 0;
    if (offset > 0) {
      this.items.splice(0, 0, ...merged.slice(0, offset));
    }
    const common = Math.min(this.items.length, merged.length);
    const recalls: number[] = [];
    for (let i = Math.max(0, offset); i < common; i++) {
      const old = this.items[i];
      if (old === merged[i]) {
        continue;
      }
      // Animate only a change to an existing row, never a newly loaded recall notice.
      if (!old.recalled && merged[i].recalled && messageKey(old) === messageKey(merged[i])) {
        recalls.push(i);
      } else {
        this.items[i] = merged[i];
      }
    }
    if (recalls.length) {
      const apply = (): void => {
        for (const index of recalls) {
          this.items[index] = merged[index];
        }
      };
      if (this.onRecall) {
        this.onRecall(apply);
      } else {
        apply();
      }
    }
    if (common < merged.length) {
      this.items.push(...merged.slice(common));
    } else if (common < this.items.length) {
      this.items.splice(common);
    }
    const latest = merged[merged.length - 1];
    if (live && latest && (!previous || (messageKey(previous) !== messageKey(latest) &&
      compareMessages(previous, latest) < 0))) {
      this.onLive?.(true);
    }
  }

  fail(status: Delivery, reason: string): void {
    if (!this.outgoingAttachment || this.outgoingAttachment instanceof Sticker) {
      this.removePending();
    }
    this.delivery = status;
    this.sendError = reason;
    if (!this.outgoingAttachment && !this.draft) {
      this.draft = this.outgoingText;
      this.draftMentions = this.outgoingMentions;
      this.replyTo = this.outgoingReply;
    }
  }

  confirm(): void {
    this.removePending();
    if (this.delivery !== Delivery.Sending && this.draft === this.outgoingText) {
      this.draft = '';
      this.draftMentions = [];
    }
    this.outgoingReply = undefined;
    this.outgoingId = '';
    this.outgoingText = '';
    this.outgoingMentions = [];
    this.outgoingAttachment = undefined;
    this.sendError = '';
    this.delivery = Delivery.Sent;
  }
}
