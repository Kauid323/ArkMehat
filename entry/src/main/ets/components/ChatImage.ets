import { ImageStore } from '../store/ImageStore';

@ComponentV2
export struct ChatImage {
  @Consumer() images: ImageStore = new ImageStore();
  @Require @Param url: string;
  @Param preview: boolean = false;
  @Event onOpen: () => void = () => {};
  @Local uri: string = '';
  @Local failed: boolean = false;
  @Local ready: boolean = false;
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
    const generation = ++this.generation;
    this.uri = '';
    this.failed = false;
    this.ready = false;
    const context = this.getUIContext().getHostContext();
    let uri = '';
    try {
      if (context && this.url) {
        uri = await this.images.uri(context.cacheDir, this.url, true);
      }
    } catch (error) {
      // Keep the placeholder in place so retrying won't shift the chat.
    }
    if (generation === this.generation) {
      this.uri = uri;
      this.failed = !uri;
    }
  }

  build() {
    Stack() {
      if (this.uri && !this.failed) {
        Image(this.uri).width('100%').height('100%').objectFit(ImageFit.Contain)
          .autoResize(this.preview).draggable(false)
          .onComplete((event) => {
            if (event?.loadingStatus === 1) {
              this.ready = true;
            }
          })
          .onError(() => { this.failed = true; })
      }
      if (this.failed) {
        Button('重新加载').fontSize(13).height(32).onClick(() => { this.load(); })
      } else if (!this.ready) {
        LoadingProgress().width(24).height(24).color('#8995AD')
      }
      if (this.preview && !this.failed) {
        Row().width('100%').height('100%').accessibilityText('查看大图').onClick(() => { this.onOpen(); })
      }
    }.width('100%').height('100%')
  }
}
