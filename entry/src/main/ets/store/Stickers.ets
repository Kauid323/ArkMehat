import { HostConfig } from 'yhclient';
import type { MessageContent, SentAttachment, StickerListResult } from 'yhclient';

export type ChatAttachment = SentAttachment | Sticker;

export class Sticker {
  readonly type: number = 7;
  readonly name: string;
  readonly imageUrl: string;
  readonly content: MessageContent;
  readonly previewKey: string;

  constructor(packId: number, id: number, name: string, key: string, url: string) {
    this.name = name;
    this.imageUrl = url;
    this.previewKey = `sticker:${packId}:${id}`;
    this.content = { imageName: key, stickerId: id, stickerPackId: packId };
  }
}

export interface StickerPack {
  id: number;
  name: string;
  items: Sticker[];
}

export function stickerPacks(result: StickerListResult): StickerPack[] {
  const packs: StickerPack[] = [];
  for (const pack of result.stickerPacks ?? []) {
    if (!pack.id || pack.delFlag) {
      continue;
    }
    const items: Sticker[] = [];
    for (const item of pack.stickerItems ?? []) {
      const key = item.url?.trim() ?? '';
      const url = HostConfig.messageImageUrl(key);
      if (item.id && !item.delFlag && url) {
        items.push(new Sticker(pack.id, item.id, item.name?.trim() || '表情', key, url));
      }
    }
    if (items.length) {
      packs.push({ id: pack.id, name: pack.name || items[0].name, items: items });
    }
  }
  return packs;
}
