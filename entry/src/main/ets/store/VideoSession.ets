import { UIContext } from '@kit.ArkUI';
import { HostConfig } from 'yhclient';
import type { ChatMessage } from 'yhclient';
import { MessageStore, messageKey } from './MessageStore';

export function videoUrl(item: ChatMessage): string {
  return item.contentType === 10 && !item.recalled ? HostConfig.messageVideoUrl(item.content?.videoUrl ?? '') : '';
}

export function videoPoster(item: ChatMessage): string {
  const content = item.content;
  const cover = HostConfig.messageImageUrl(content?.imageUrl ?? '') || HostConfig.messageImageUrl(content?.imageName ?? '');
  const url = videoUrl(item);
  return cover || (!url || url.includes('?') ? '' : url + '?vframe/jpg/offset/0/w/360');
}

export class VideoBounds {
  x: number;
  y: number;
  width: number;
  height: number;

  constructor(x: number, y: number, width: number, height: number) {
    this.x = x;
    this.y = y;
    this.width = width;
    this.height = height;
  }
}

// The source row may move while the keyboard closes or the window rotates.
export function cardBounds(ui: UIContext, key: string): VideoBounds | undefined {
  const card = ui.getFrameNodeById('video:' + key);
  if (!card) { return undefined; }
  const pos = card.getPositionToWindowWithTransform();
  const size = card.getMeasuredSize();
  return new VideoBounds(pos.x, pos.y, ui.px2vp(size.width), ui.px2vp(size.height));
}

@ObservedV2
export class VideoSession {
  @Trace item?: ChatMessage;
  store?: MessageStore;
  origin: string = '';
  bounds: VideoBounds = new VideoBounds(0, 0, 180, 120);
  onKey?: (event: KeyEvent) => boolean;
  back?: () => void;
  private finish?: (forward?: ChatMessage) => void;

  show(ui: UIContext, store: MessageStore, item: ChatMessage, finish: (forward?: ChatMessage) => void): void {
    this.origin = messageKey(item);
    this.bounds = cardBounds(ui, this.origin) ?? this.bounds;
    this.store = store;
    this.finish = finish;
    this.item = item;
  }

  dismiss(forward?: ChatMessage): void {
    const done = this.finish;
    this.finish = undefined;
    this.onKey = undefined;
    this.back = undefined;
    this.item = undefined;
    this.store = undefined;
    done?.(forward);
  }
}
