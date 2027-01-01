export interface ArticleBlock {
  text: string;
  image: string;
}

// Preserve text and unsupported links verbatim. Media requests still go through yhclient.
export function articleBlocks(content: string, type: number): ArticleBlock[] {
  if (type !== 2) {
    return [{ text: content, image: '' }];
  }
  const blocks: ArticleBlock[] = [];
  const pattern = /!\[([^\]\n]*)\]\((https?:\/\/chat-img[123]?\.jwznb\.com\/[^\s\\()]+)\)/gi;
  let offset = 0;
  let hit = pattern.exec(content);
  while (hit && blocks.length < 40) {
    if (hit.index > offset) {
      blocks.push({ text: content.slice(offset, hit.index), image: '' });
    }
    blocks.push({ text: hit[1], image: hit[2] });
    offset = pattern.lastIndex;
    hit = pattern.exec(content);
  }
  if (offset < content.length) {
    blocks.push({ text: content.slice(offset), image: '' });
  }
  return blocks;
}
