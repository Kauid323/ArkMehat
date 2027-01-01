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

  async resolve(row: ChatMessage, history: ChatMessage[]): Promise<MessagePart[]> {
    const ids = Array.from(new Set<string>(row.content?.at ?? []));
    const candidates: Mention[] = [];
    const missing: string[] = [];
    for (const id of ids) {
      if (!id || id === 'all' || id === '0') {
        continue;
      }
      let target = this.names.get(id);
      if (!target || !row.text.includes('@' + target.name)) {
        const sender = history.find(item => item.senderId === id && !!item.nickname &&
          item.nickname !== '我' && row.text.includes('@' + item.nickname));
        if (sender) {
          target = { id: id, name: sender.nickname, type: sender.senderType === 3 ? 3 : 1, avatarUrl: sender.avatarUrl };
          this.remember(target);
        }
      }
      if (target && row.text.includes('@' + target.name)) {
        candidates.push(target);
      } else if (!target) {
        missing.push(id);
      }
    }
    for (let i = 0; i < missing.length && this.session.isActive(); i += 4) {
      const batch = missing.slice(i, i + 4).map((id: string) => {
        const request = this.pending.get(id) ?? this.lookup(id);
        this.pending.set(id, request);
        return request;
      });
      const resolved = await Promise.all(batch);
      for (const target of resolved) {
        if (target) {
          candidates.push(target);
        }
      }
    }
    candidates.sort((a: Mention, b: Mention) => b.name.length - a.name.length);
    const parts: MessagePart[] = [];
    let start = 0;
    let at = row.text.indexOf('@');
    while (at >= 0) {
      const match = candidates.find(target => row.text.startsWith(target.name, at + 1));
      if (!match || candidates.some(other => other.name === match.name && other.id !== match.id)) {
        at = row.text.indexOf('@', at + 1);
        continue;
      }
      if (at > start) {
        parts.push({ text: row.text.slice(start, at) });
      }
      start = at + match.name.length + 1;
      parts.push({ text: row.text.slice(at, start), target: match });
      at = row.text.indexOf('@', start);
    }
    if (start < row.text.length) {
      parts.push({ text: row.text.slice(start) });
    }
    return parts;
  }
}
