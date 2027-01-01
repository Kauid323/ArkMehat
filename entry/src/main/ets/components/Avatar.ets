import { image } from '@kit.ImageKit';
import { ImageStore } from '../store/ImageStore';

@ComponentV2
export struct Avatar {
  @Require @Param url: string;
  @Require @Param name: string;
  @Param avatarSize: number = 38;
  @Event onPhoto: (photo: image.PixelMap) => void = () => {};
  @Consumer() images: ImageStore = new ImageStore();
  @Local photo: image.PixelMap | undefined = undefined;
  private generation: number = 0;

  aboutToAppear(): void {
    this.load();
  }

  aboutToDisappear(): void {
    this.generation++;
  }

  @Monitor('url')
  onUrlChange(): void {
    this.load();
  }

  private async load(): Promise<void> {
    const current = ++this.generation;
    const context = this.getUIContext().getHostContext();
    this.photo = this.images.cachedAvatar(this.url);
    if (this.photo) {
      this.onPhoto(this.photo);
    } else if (context && this.url) {
      try {
        const photo = await this.images.avatar(context.cacheDir, this.url);
        if (current === this.generation) {
          this.photo = photo;
          if (photo) {
            this.onPhoto(photo);
          }
        }
      } catch (error) {
        // Retain the initial when offline or if the image cannot be decoded.
      }
    }
  }

  build() {
    Stack() {
      if (this.photo) {
        Image(this.photo).width(this.avatarSize).height(this.avatarSize).objectFit(ImageFit.Cover).draggable(false)
      } else {
        Text(Array.from(this.name)[0] || '#').fontSize(this.avatarSize * 0.42).fontColor($r('app.color.avatar_text'))
          .width('100%').height('100%').textAlign(TextAlign.Center).backgroundColor($r('app.color.accent_soft'))
      }
    }.width(this.avatarSize).height(this.avatarSize).borderRadius(this.avatarSize / 2).clip(true)
  }
}
