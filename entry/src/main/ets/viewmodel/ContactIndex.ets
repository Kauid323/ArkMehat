import type { Conversation, SessionScope } from 'yhclient';
import { conversation } from './Actions';

export async function addressBook(session: SessionScope): Promise<Conversation[]> {
  const rows: Conversation[] = [];
  const seen = new Set<string>();
  const book = await session.api.friend.addressBookList.execute({});
  for (const section of book.list) {
    const type = section.chatType || (section.title === '用户' ? 1 :
      section.title.includes('群聊') ? 2 : section.title === '机器人' ? 3 : 0);
    for (const entry of section.list) {
      const key = type + ':' + entry.id;
      if (!entry.id || seen.has(key)) {
        continue;
      }
      seen.add(key);
      rows.push(conversation(entry.id, type, entry.name || entry.nickname, entry.avatarUrl));
    }
  }
  return rows;
}

export class ContactEntry {
  item: Conversation;
  letter: string;
  searchKey: string;

  constructor(item: Conversation, index: string) {
    this.item = item;
    const upper = index.toUpperCase();
    this.letter = /^[A-Z]$/.test(upper) ? upper : '#';
    this.searchKey = (item.name + ' ' + item.chatId).toLowerCase();
  }
}

export function sortContacts(items: Conversation[], initial: (text: string) => string): ContactEntry[] {
  const rows = items.map(item => new ContactEntry(item, initial(item.name.trim())));
  return rows.sort((a: ContactEntry, b: ContactEntry) => {
    if (a.letter === b.letter) {
      return a.item.name.localeCompare(b.item.name, 'zh-CN');
    }
    return a.letter === '#' || (b.letter !== '#' && a.letter > b.letter) ? 1 : -1;
  });
}

export class ContactIndex {
  rows: ContactEntry[] = [];
  letters: string[] = [];
  starts: number[] = [];

  constructor(entries: ContactEntry[], category: number, query: string) {
    const word = query.trim().toLowerCase();
    for (const entry of entries) {
      if ((category && entry.item.chatType !== category) || !entry.searchKey.includes(word)) {
        continue;
      }
      if (this.letters[this.letters.length - 1] !== entry.letter) {
        this.letters.push(entry.letter);
        this.starts.push(this.rows.length);
      }
      this.rows.push(entry);
    }
  }
}
