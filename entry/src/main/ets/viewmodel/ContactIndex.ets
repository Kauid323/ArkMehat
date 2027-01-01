import type { Conversation } from 'yhclient';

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
