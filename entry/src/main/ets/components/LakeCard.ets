import { effectKit } from '@kit.ArkGraphics2D';
import type { image } from '@kit.ImageKit';
import type { LakesideListResultListItem } from 'yhclient';
import { Avatar } from './Avatar';
import { Motion } from './Motion';

const FALLBACK: string[] = ['5187DB', '189C91', '9770CD', 'DC8753', 'CD668A'];
const accents: Map<string, string> = new Map();

@ComponentV2
export struct LakeCard {
  @Require @Param item: LakesideListResultListItem;
  @Param preview: boolean = false;
  @Local accent: string = '';

  @Computed
  get artwork(): string {
    const source = this.item.source;
    return this.item.content?.icon || source?.avatarUrl || source?.avatar || source?.senderAvatar ||
      this.item.publisher?.avatarUrl || '';
  }

  @Computed
  get title(): string {
    const source = this.item.source;
    return source?.nickname || source?.title || source?.name || this.item.content?.name || this.item.sourceId || '湖畔';
  }

  @Computed
  get tint(): string {
    return this.accent || FALLBACK[this.title.charCodeAt(0) % FALLBACK.length];
  }

  @Monitor('artwork')
  resetTint(): void {
    this.accent = accents.get(this.artwork) || '';
  }

  private async extract(photo: image.PixelMap): Promise<void> {
    const url = this.artwork;
    const cached = accents.get(url);
    if (cached) {
      this.accent = cached;
      return;
    }
    try {
      const picker = await effectKit.createColorPicker(photo);
      const main = picker.getLargestProportionColor();
      if (!main) {
        return;
      }
      // White margins on logos often dominate the image. Prefer a colorful detail in that case.
      const color = Math.max(main.red, main.green, main.blue) - Math.min(main.red, main.green, main.blue) < 32 ?
        picker.getHighestSaturationColor() : main;
      if (!color || this.artwork !== url ||
        Math.max(color.red, color.green, color.blue) - Math.min(color.red, color.green, color.blue) < 16) {
        return;
      }
      this.accent = ((color.red << 16) | (color.green << 8) | color.blue).toString(16).padStart(6, '0');
      if (accents.size >= 128) {
        accents.delete(accents.keys().next().value);
      }
      accents.set(url, this.accent);
    } catch (_error) {
      // Keep the stable title tint for unsupported images.
    }
  }

  build() {
    Column({ space: 6 }) {
      Row({ space: 8 }) {
        Avatar({ url: this.artwork, name: this.title, avatarSize: 30,
          onPhoto: (photo: image.PixelMap) => { this.extract(photo); } })
        Text((['', '群聊', '分区', '文章', '产品'][this.item.type || 0] || '湖畔') + ' · ' +
          (this.item.publisher?.nickname || this.item.source?.senderNickname || this.item.sourceId || ''))
          .fontSize(12).opacity(0.75).layoutWeight(1).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
      }
      Text(this.title).fontSize(16).fontWeight(FontWeight.Medium).maxLines(this.preview ? 1 : 3)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
      Text(this.item.content?.caption || this.item.source?.introduction || this.item.content?.description ||
        this.item.content?.introduction || this.item.source?.content ||
        (this.item.type === 2 ? (this.item.source?.postNum ?? 0) + ' 篇文章' : ''))
        .fontSize(13).opacity(0.8).maxLines(this.preview ? 2 : 8).textOverflow({ overflow: TextOverflow.Ellipsis })
      if (!this.preview && this.item.content?.url) {
        Text(this.item.content.url).copyOption(CopyOptions.LocalDevice).fontSize(12).maxLines(2)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
      }
    }.width('100%').height(this.preview ? '100%' : undefined).alignItems(HorizontalAlign.Start)
    .justifyContent(FlexAlign.Start).padding(12).borderRadius(Motion.card)
    .backgroundColor($r('app.color.profile_card'))
    .linearGradient({ angle: 145, colors: [['#48' + this.tint, 0], ['#1A' + this.tint, 0.55], ['#08' + this.tint, 1]] })
  }
}