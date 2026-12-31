import { AvatarStore } from '../store/AvatarStore';

@ComponentV2
export struct Avatar {
  @Require @Param url: string;
  @Require @Param name: string;
  @Param avatarSize: number = 38;
  @Consumer() avatars: AvatarStore = new AvatarStore();
  @Local uri: string = '';
  @Local decoded: boolean = false;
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
    this.decoded = false;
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
      if (this.uri) {
        Image(this.uri).width(this.avatarSize).height(this.avatarSize).objectFit(ImageFit.Cover)
          .onComplete((event) => {
            if (event?.loadingStatus === 1) {
              this.decoded = true;
            }
          })
          .onError(() => { this.decoded = false; })
      }
      if (!this.decoded) {
        Text(Array.from(this.name)[0] || '#').fontSize(this.avatarSize * 0.42).fontColor('#3458DB')
          .width('100%').height('100%').textAlign(TextAlign.Center).backgroundColor('#E9EDFF')
      }
    }.width(this.avatarSize).height(this.avatarSize).borderRadius(this.avatarSize / 2).clip(true)
  }
}
