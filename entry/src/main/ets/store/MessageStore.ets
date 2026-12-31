import type { ChatMessage } from 'yhclient';

export enum Delivery {
  Pending, Sending, Sent, Failed, Uncertain
}

export function messageKey(item: ChatMessage): string {
  return item.msgId ? `id:${item.msgId}` : `seq:${item.sequence}`;
}

// Timestamps are only a fallback: edits and recalls must never move a message.
function compareMessages(a: ChatMessage, b: ChatMessage): number {
  if (a.sequence && b.sequence) {
    return a.sequence - b.sequence;
  }
  return a.sendTime - b.sendTime || a.sequence - b.sequence || a.msgId.localeCompare(b.msgId);
}

@ObservedV2
export class MessageStore {
  @Trace items: ChatMessage[] = [];
  @Trace draft: string = '';
  @Trace delivery: Delivery = Delivery.Sent;
  @Trace sendError: string = '';
  @Trace hasEarlier: boolean = true;
  outgoingId: string = '';
  outgoingText: string = '';

  cursor(): string {
    return this.items.find((item: ChatMessage) => !!item.msgId)?.msgId ?? '';
  }

  // The server can return either order, overlap a previous page, or repeat it entirely.
  merge(page: ChatMessage[], earlier: boolean): void {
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
    let overlap = false;
    const originalKeys = new Set(byId.keys());
    for (const item of page) {
      const old = byId.get(messageKey(item)) ?? (item.sequence ? bySeq.get(item.sequence) : undefined);
      if (old) {
        overlap = overlap || originalKeys.has(messageKey(old));
        if (old.recalled || (!item.recalled && old.updateTime > item.updateTime)) {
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
    // A disjoint refresh must not leave a hole between two windows of history.
    if (!earlier && !overlap && this.items.length > 0) {
      for (const key of originalKeys) {
        byId.delete(key);
      }
    }
    const merged = Array.from(byId.values()).sort(compareMessages);
    const first = merged.find((item: ChatMessage) => !!item.msgId);
    this.hasEarlier = !!first && (!earlier || first.msgId !== cursor);
    if (earlier && this.items.length > 0) {
      // Repeat observes a prefix splice. Replacing the whole array loses the reading anchor.
      const offset = merged.findIndex((item: ChatMessage) => messageKey(item) === messageKey(this.items[0]));
      if (offset > 0) {
        this.items.splice(0, 0, ...merged.slice(0, offset));
      }
      for (let i = Math.max(0, offset); i < merged.length; i++) {
        if (this.items[i] !== merged[i]) {
          this.items[i] = merged[i];
        }
      }
      this.items.length = merged.length;
    } else {
      this.items = merged;
    }
    if (this.outgoingId && byId.has(`id:${this.outgoingId}`)) {
      this.confirm();
    }
  }

  confirm(): void {
    if (this.draft === this.outgoingText) {
      this.draft = '';
    }
    this.outgoingId = '';
    this.outgoingText = '';
    this.sendError = '';
    this.delivery = Delivery.Sent;
  }
}
