import { AvatarStore } from '../store/AvatarStore';

@ComponentV2
export struct Avatar {
  @Require @Param url: string;
  @Require @Param name: string;
  @Param avatarSize: number = 38;
  @Consumer() avatars: AvatarStore = new AvatarStore();
  @Local uri: string = '';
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
    this.uri = '';
    if (context && this.url) {
      try {
        const uri = await this.avatars.uri(context.cacheDir, this.url);
        if (current === this.generation) {
          this.uri = uri;
        }
      } catch (error) {
        // Retain the initial when offline or if the image cannot be decoded.
      }
    }
  }

  build() {
    Stack() {
      Text(Array.from(this.name)[0] || '#').fontSize(this.avatarSize * 0.42).fontColor('#3458DB')
      if (this.uri) {
        Image(this.uri).width(this.avatarSize).height(this.avatarSize).objectFit(ImageFit.Cover)
      }
    }.width(this.avatarSize).height(this.avatarSize).backgroundColor('#E9EDFF').borderRadius(this.avatarSize / 2).clip(true)
  }
}
