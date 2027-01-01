import { Chip, ChipSize, SymbolGlyphModifier } from '@kit.ArkUI';
import { ImageStore } from '../store/ImageStore';
import type { Mention } from '../store/Mentions';

@ComponentV2
export struct MentionChip {
  @Require @Param target: Mention;
  @Event onRemove: () => void = () => {};
  @Consumer() images: ImageStore = new ImageStore();
  @Local avatar: string = '';

  aboutToAppear(): void {
    this.loadAvatar();
  }

  private async loadAvatar(): Promise<void> {
    const context = this.getUIContext().getHostContext();
    const url = this.target.avatarUrl.trim();
    if (!context || !url) {
      return;
    }
    try {
      this.avatar = await this.images.uri(context.cacheDir, url.startsWith('//') ? 'https:' + url : url);
    } catch (_) {
      // Keep the symbol when the avatar is unavailable.
    }
  }

  build() {
    Chip({
      size: ChipSize.SMALL,
      prefixIcon: this.avatar ? { src: this.avatar, size: { width: 20, height: 20 } } : undefined,
      prefixSymbol: this.avatar ? undefined : { normal: new SymbolGlyphModifier($r('sys.symbol.person')) },
      label: { text: this.target.name },
      suffixSymbol: { normal: new SymbolGlyphModifier($r('sys.symbol.xmark')).fontSize(14) },
      suffixSymbolOptions: {
        action: () => { this.onRemove(); },
        normalAccessibility: { accessibilityText: '移除对' + this.target.name + '的提及' }
      }
    })
  }
}
