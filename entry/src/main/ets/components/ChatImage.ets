import { ActionIcon } from './ActionIcon';
import { unifiedDataChannel } from '@kit.ArkData';
import { transferableImage } from '../storage/ImageExport';
import { ImageStore } from '../store/ImageStore';

@ComponentV2
export struct ChatImage {
  @Consumer() images: ImageStore = new ImageStore();
  @Require @Param url: string;
  @BuilderParam menu?: () => void;
  @Param preview: boolean = false;
  @Param thumbnailFit: ImageFit = ImageFit.Contain;
  @Param thumbnail: boolean = false;
  @Event onOpen: () => void = () => {};
  @Local uri: string = '';
  @Local failed: boolean = false;
  @Local ready: boolean = false;
  private dragUri: string = '';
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
    this.dragUri = '';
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

  private async prepareDrag(): Promise<void> {
    const generation = this.generation;
    try {
      const file = await transferableImage(this.uri);
      if (generation === this.generation) {
        this.dragUri = file;
      }
    } catch (error) {
      // The original cache URI is still usable if a named copy cannot be made.
    }
  }

  @Styles
  imageDrag() {
    .width('100%').height('100%').draggable(this.ready)
    .onPreDrag((status: PreDragStatus) => {
      if (status === PreDragStatus.ACTION_DETECTING_STATUS && !this.dragUri) {
        this.prepareDrag();
      }
    })
    .onDragStart((event: DragEvent): DragItemInfo => {
      const record = new unifiedDataChannel.Image();
      record.imageUri = this.dragUri || this.uri;
      event.setData(new unifiedDataChannel.UnifiedData(record));
      return {};
    })
  }

  build() {
    Stack() {
      if (this.uri && !this.failed) {
        if (this.thumbnail) {
          Image(this.uri).objectFit(this.thumbnailFit).autoResize(true).draggable(false).width('100%').height('100%')
            .onComplete((event) => { if (event?.loadingStatus === 1) { this.ready = true; } })
            .onError(() => { this.failed = true; })
        } else if (this.menu) {
          Image(this.uri).objectFit(ImageFit.Contain).autoResize(this.preview).imageDrag()
            .bindContextMenuWithResponse(this.menu, { preview: MenuPreviewMode.IMAGE })
            .onComplete((event) => { if (event?.loadingStatus === 1) { this.ready = true; } })
            .onError(() => { this.failed = true; })
        } else {
          Image(this.uri).objectFit(ImageFit.Contain).autoResize(this.preview).imageDrag()
            .onComplete((event) => { if (event?.loadingStatus === 1) { this.ready = true; } })
            .onError(() => { this.failed = true; })
        }
      }
      if (this.failed && this.thumbnail) {
        SymbolGlyph($r('sys.symbol.picture')).fontSize(20).opacity(0.5)
      } else if (this.failed) {
        ActionIcon({ icon: $r('sys.symbol.arrow_clockwise'), label: '重新加载' }).onClick(() => { this.load(); })
      } else if (!this.ready) {
        LoadingProgress().width(24).height(24).color($r('sys.color.ohos_id_color_text_secondary'))
      }
    }.width('100%').height('100%')
    .accessibilityText(this.preview ? '查看大图' : '图片')
    .onClick(this.preview && !this.failed ? () => { this.onOpen(); } : undefined)
  }
}
