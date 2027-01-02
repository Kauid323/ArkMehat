import type { ChatMessage, SessionScope } from 'yhclient';

export interface Mention {
  id: string;
  name: string;
  type: number;
  avatarUrl: string;
}

export interface MessagePart {
  text: string;
  target?: Mention;
}

export interface DraftMention {
  key: number;
  target: Mention;
  offset: number;
}

// Keep an ID only while its original @name survives the edit.
export function updateMentions(before: string, after: string, marks: DraftMention[]): DraftMention[] {
  if (!marks.length || before === after) {
    return marks;
  }
  let start = 0;
  while (start < before.length && before[start] === after[start]) {
    start++;
  }
  let end = before.length;
  const delta = after.length - before.length;
  while (end > start && end + delta > start && before[end - 1] === after[end + delta - 1]) {
    end--;
  }
  const kept: DraftMention[] = [];
  for (const mark of marks) {
    if (mark.offset + mark.target.name.length + 1 <= start) {
      kept.push(mark);
    } else if (mark.offset >= end) {
      kept.push({ key: mark.key, target: mark.target, offset: mark.offset + delta });
    }
  }
  return kept;
}

// Per conversation: a plain @name is usable only when it identifies one sender.
export class MentionIndex {
  private byId: Map<string, Mention> = new Map();
  private byName: Map<string, string> = new Map();

  add(row: ChatMessage): void {
    const id = row.senderId;
    const name = row.nickname;
    if (!id || !name || name === '我' || this.byId.get(id)?.name === name) {
      return;
    }
    const owner = this.byName.get(name);
    this.byName.set(name, owner === undefined || owner === id ? id : '');
    this.byId.set(id, { id: id, name: name, type: row.senderType === 3 ? 3 : 1, avatarUrl: row.avatarUrl });
  }

  sender(id: string): Mention | undefined {
    return this.byId.get(id);
  }

  named(name: string): Mention | undefined {
    const id = this.byName.get(name);
    return id ? this.byId.get(id) : undefined;
  }
}
export class MentionResolver {
  private readonly session: SessionScope;
  private readonly names: Map<string, Mention> = new Map();
  private readonly pending: Map<string, Promise<Mention | undefined>> = new Map();

  constructor(session: SessionScope) {
    this.session = session;
  }

  remember(target: Mention): void {
    this.names.set(target.id, target);
  }

  private async lookupUser(id: string): Promise<Mention | undefined> {
    try {
      const user = await this.session.api.user.getUser.execute(id);
      if (user.id === id && user.name && this.session.isActive()) {
        return { id: id, type: 1, name: user.name, avatarUrl: user.avatarUrl };
      }
    } catch (_) {
      // The at field contains IDs without a user/bot discriminator.
    }
    return undefined;
  }

  private async lookup(id: string): Promise<Mention | undefined> {
    try {
      let target = await this.lookupUser(id);
      if (!target && this.session.isActive()) {
        const bot = await this.session.api.bot.botInfo.execute(id);
        if (bot.id === id && bot.name && this.session.isActive()) {
          target = { id: id, type: 3, name: bot.name, avatarUrl: bot.avatarUrl };
        }
      }
      if (target) {
        this.remember(target);
        return target;
      }
    } catch (_) {
      // Unresolved names stay selectable as ordinary text.
    } finally {
      this.pending.delete(id);
    }
    return undefined;
  }

  resolve(row: ChatMessage, index: MentionIndex, update: (parts: MessagePart[]) => void): void {
    const ids = Array.from(new Set<string>((row.content?.at ?? []).filter(id => !!id && id !== 'all' && id !== '0')));
    const candidates: Mention[] = [];
    const missing: string[] = [];
    for (const id of ids) {
      const target = this.names.get(id) ?? index.sender(id);
      if (target) {
        candidates.push(target);
      } else {
        missing.push(id);
        candidates.push({ id: id, type: 1, name: id, avatarUrl: '' });
      }
    }
    update(this.split(row.text, candidates, index, !row.content?.at?.length));
    if (missing.length) {
      this.loadNames(missing, candidates, row.text, index, update);
    }
  }

  private async loadNames(missing: string[], candidates: Mention[], text: string, index: MentionIndex,
    update: (parts: MessagePart[]) => void): Promise<void> {
    for (let i = 0; i < missing.length && this.session.isActive(); i += 4) {
      const batch = missing.slice(i, i + 4).map((id: string) => {
        const request = this.pending.get(id) ?? this.lookup(id);
        this.pending.set(id, request);
        return request;
      });
      const resolved = await Promise.all(batch);
      for (const target of resolved) {
        if (target) {
          candidates[candidates.findIndex(item => item.id === target.id)] = target;
        }
      }
      update(this.split(text, candidates, index, false));
    }
  }

  private split(text: string, candidates: Mention[], index: MentionIndex, plain: boolean): MessagePart[] {
    const parts: MessagePart[] = [];
    const markers = /[@＠]/g;
    const single = candidates.length === 1 && (text.match(markers)?.length === 1);
    let start = 0;
    let marker: RegExpExecArray | null = markers.exec(text);
    while (marker) {
      const at = marker.index;
      const body = text.slice(at + 1);
      const label = body.match(/^[^\s@＠,，。！!？?、:：;；*~`\[\]()（）<>]+/)?.[0] ?? '';
      let target: Mention | undefined = undefined;
      let length = 0;
      if (plain) {
        if (!at || !/[a-zA-Z0-9._%+-]/.test(text[at - 1])) {
          target = index.named(label) ?? index.sender(label);
          length = label.length;
        }
      } else {
        for (const person of candidates) {
          const size = label === person.id ? label.length : (person.name !== person.id && body.startsWith(person.name) ? person.name.length : 0);
          if (size > length) {
            target = person;
            length = size;
          } else if (size === length) {
            target = undefined;
          }
        }
        // One explicit ID and one marker still identify a renamed member or group alias.
        if (single && !length && label) {
          const person = candidates[0];
          target = { id: person.id, name: label, type: person.type, avatarUrl: person.avatarUrl };
          length = label.length;
        }
      }
      if (target && length) {
        if (at > start) {
          parts.push({ text: text.slice(start, at) });
        }
        start = at + length + 1;
        parts.push({ text: text.slice(at, start), target: target });
        markers.lastIndex = start;
      }
      marker = markers.exec(text);
    }
    if (start && start < text.length) {
      parts.push({ text: text.slice(start) });
    }
    return parts;
  }
}
