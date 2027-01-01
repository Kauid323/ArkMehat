import type { ChatMessage, SentAttachment } from 'yhclient';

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

@ObservedV2
export class MessageStore {
  @Trace items: ChatMessage[] = [];
  @Trace replyTo?: ChatMessage;
  outgoingReply?: ChatMessage;
  @Trace draft: string = '';
  @Trace delivery: Delivery = Delivery.Sent;
  @Trace sendError: string = '';
  @Trace hasEarlier: boolean = true;
  outgoingId: string = '';
  outgoingText: string = '';
  @Trace pendingMessage?: PendingMessage;
  @Trace outgoingAttachment?: SentAttachment;

  onLive?: () => void;
  onInsert?: (apply: () => void, atEnd: boolean) => void;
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
    const changed: ChatMessage = {
      msgId: id, sequence: old.sequence, senderId: old.senderId, senderType: old.senderType,
      nickname: old.nickname, avatarUrl: old.avatarUrl, position: old.position, contentType: old.contentType,
      text: recall ? '' : text, quote: recall ? '' : old.quote, parentId: recall ? undefined : old.parentId,
      sendTime: old.sendTime, updateTime: old.updateTime, edited: !recall, recalled: recall
    };
    this.push(changed, recall ? 'recall_message' : 'edit_message');
  }

  appendStream(id: string, delta: string): void {
    const item = this.find(id);
    if (!item || item.recalled || !delta || this.blocked.has(id)) {
      return;
    }
    // Replace the row object so Repeat rebinds its text without changing the key.
    const copy: ChatMessage = {
      msgId: item.msgId, sequence: item.sequence, senderId: item.senderId, senderType: item.senderType,
      nickname: item.nickname, avatarUrl: item.avatarUrl, position: item.position, contentType: item.contentType,
      imageUrl: item.imageUrl, imageWidth: item.imageWidth, imageHeight: item.imageHeight,
      text: item.text, quote: item.quote, sendTime: item.sendTime, updateTime: item.updateTime,
      edited: item.edited, recalled: item.recalled
    };
    copy.text = (item.text === '[暂不支持的消息]' ? '' : item.text) + delta;
    const index = this.items.indexOf(item);
    this.items[index] = copy;
    if (index === this.items.length - 1) {
      this.onLive?.();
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

  private insert(apply: () => void, atEnd: boolean): void {
    if (this.onInsert) {
      this.onInsert(apply, atEnd);
    } else {
      apply();
    }
  }

  beginText(selfId: string): void {
    const row = this.localRow(selfId, this.outgoingId, 0);
    this.pendingMessage = new PendingMessage('', row);
    this.insert(() => { this.items.push(row); }, true);
  }

  beginMedia(selfId: string, msgId: string, uri: string, type: number, name: string): PendingMessage {
    const row = this.localRow(selfId, msgId, 0);
    row.contentType = type;
    row.text = name;
    const pending = new PendingMessage(uri, row);
    this.pendingMessage = pending;
    this.insert(() => { this.items.push(row); }, true);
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
    const sent: ChatMessage = {
      msgId: msgId, sequence: sequence, senderId: id, senderType: 1,
      nickname: previous?.nickname || '我', avatarUrl: previous?.avatarUrl || '', position: 'right',
      contentType: this.outgoingAttachment?.type ?? 1,
      text: this.outgoingAttachment ? (this.outgoingAttachment.type === 2 ? '[图片]' :
        this.outgoingAttachment.type === 4 ? '[文件] ' + this.outgoingAttachment.name : '[视频]') : this.outgoingText,
      imageUrl: this.outgoingAttachment?.imageUrl ?? '',
      imageWidth: this.outgoingAttachment?.width ?? 0, imageHeight: this.outgoingAttachment?.height ?? 0,
      parentId: this.outgoingReply?.msgId,
      quote: this.outgoingReply ? this.outgoingReply.nickname + ': ' + this.outgoingReply.text : '', sendTime: this.pendingMessage?.row.sendTime ?? Date.now(), updateTime: 0,
      edited: false, recalled: false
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
        this.insert(() => { this.items.splice(0, 0, ...prefix); }, false);
      }
      return;
    }
    const merged = Array.from(byId.values()).sort(compareMessages);
    const first = merged.find((item: ChatMessage) => !!item.msgId);
    if (earlier || !this.items.length) {
      this.hasEarlier = !!first && (!earlier || first.msgId !== cursor);
    }
    // Preserve Repeat's visible anchor for socket appends and their subsequent HTTP reconciliation.
    const apply = (): void => {
      const offset = earlier && this.items.length ?
        merged.findIndex((item: ChatMessage) => messageKey(item) === messageKey(this.items[0])) : 0;
      if (offset > 0) {
        this.items.splice(0, 0, ...merged.slice(0, offset));
      }
      const common = Math.min(this.items.length, merged.length);
      for (let i = Math.max(0, offset); i < common; i++) {
        if (this.items[i] !== merged[i]) {
          this.items[i] = merged[i];
        }
      }
      if (common < merged.length) {
        this.items.push(...merged.slice(common));
      } else if (common < this.items.length) {
        this.items.splice(common);
      }
    };
    const latest = merged[merged.length - 1];
    if (merged.length > this.items.length) {
      this.insert(apply, !earlier && (!previous || messageKey(latest) !== messageKey(previous)));
    } else {
      apply();
    }
    if (live && latest && (!previous || (messageKey(previous) !== messageKey(latest) &&
      compareMessages(previous, latest) < 0))) {
      this.onLive?.();
    }
  }

  fail(status: Delivery, reason: string): void {
    if (!this.outgoingAttachment) {
      this.removePending();
    }
    this.delivery = status;
    this.sendError = reason;
    if (!this.draft) {
      this.draft = this.outgoingText;
      this.replyTo = this.outgoingReply;
    }
  }

  confirm(): void {
    this.removePending();
    if (this.delivery !== Delivery.Sending && this.draft === this.outgoingText) {
      this.draft = '';
    }
    this.outgoingReply = undefined;
    this.outgoingId = '';
    this.outgoingText = '';
    this.outgoingAttachment = undefined;
    this.sendError = '';
    this.delivery = Delivery.Sent;
  }
}
