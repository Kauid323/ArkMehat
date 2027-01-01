import type { ChatMessage } from 'yhclient';
import { ChatImage } from '../components/ChatImage';
import { MessageStore, messageKey } from '../store/MessageStore';

@ComponentV2
export struct ImageViewer {
  @Require @Param store: MessageStore;
  @Require @Param initialKey: string;
  @Event onClose: () => void = () => {};
  @Local selected: string = '';
  @Local zoom: number = 1;
  @Local dx: number = 0;
  @Local dy: number = 0;
  private startZoom: number = 1;
  private startX: number = 0;
  private startY: number = 0;
  private viewportWidth: number = 0;
  private viewportHeight: number = 0;

  @Computed
  get photos(): ChatMessage[] {
    return this.store.items.filter((item: ChatMessage) => !!item.imageUrl && !item.recalled && item.position !== 'center');
  }

  @Computed
  get currentIndex(): number {
    return this.photos.findIndex((item: ChatMessage) => messageKey(item) === (this.selected || this.initialKey));
  }

  private limit(value: number, extent: number): number {
    const bound = extent * (this.zoom - 1) / 2;
    return Math.max(-bound, Math.min(bound, value));
  }

  private setZoom(value: number): void {
    this.zoom = Math.min(6, Math.max(1, value));
    this.dx = this.limit(this.dx, this.viewportWidth);
    this.dy = this.limit(this.dy, this.viewportHeight);
  }

  private move(offset: number): void {
    const next = this.photos[this.currentIndex + offset];
    if (next) {
      this.setZoom(1);
      this.selected = messageKey(next);
    }
  }

  @Builder
  photo() {
    Stack() {
      ChatImage({ url: this.photos[this.currentIndex]?.imageUrl ?? '' })
        .scale({ x: this.zoom, y: this.zoom }).translate({ x: this.dx, y: this.dy })
    }.width('100%').height('100%').clip(true)
    .onAreaChange((oldArea: Area, area: Area) => {
      this.viewportWidth = Number(area.width);
      this.viewportHeight = Number(area.height);
      this.setZoom(this.zoom);
    })
    .gesture(GestureGroup(GestureMode.Exclusive,
      PinchGesture().onActionStart(() => { this.startZoom = this.zoom; })
        .onActionUpdate((event: GestureEvent) => { this.setZoom(this.startZoom * event.scale); }),
      PanGesture().onActionStart(() => {
        this.startX = this.dx;
        this.startY = this.dy;
      }).onActionUpdate((event: GestureEvent) => {
        if (this.zoom > 1) {
          this.dx = this.limit(this.startX + event.offsetX, this.viewportWidth);
          this.dy = this.limit(this.startY + event.offsetY, this.viewportHeight);
        }
      }).onActionEnd((event: GestureEvent) => {
        if (this.zoom === 1 && Math.abs(event.offsetX) > Math.max(40, Math.abs(event.offsetY))) {
          this.move(event.offsetX < 0 ? 1 : -1);
        }
      }),
      TapGesture({ count: 2 }).onAction(() => {
        this.getUIContext().animateTo({ duration: 180, curve: Curve.EaseOut }, () => {
          this.setZoom(this.zoom > 1 ? 1 : 2.5);
        });
      }),
      TapGesture().onAction(() => { this.onClose(); })
    ))
  }

  build() {
    NavDestination() {
      Stack({ alignContent: Alignment.Top }) {
        if (this.currentIndex >= 0) {
          this.photo()
        } else {
          Text('图片已不可用').fontColor(Color.White).textAlign(TextAlign.Center).width('100%').height('100%')
        }
        Row() {
          Button({ type: ButtonType.Circle }) {
            SymbolGlyph($r('sys.symbol.xmark')).fontSize(19).fontColor([Color.White])
          }.width(40).height(40).padding(0).backgroundColor('#88000000').accessibilityText('关闭图片')
          .onClick(() => { this.onClose(); })
          Blank()
          if (this.currentIndex >= 0) {
            Text(`${this.currentIndex + 1} / ${this.photos.length}`).fontColor(Color.White).fontSize(14)
              .padding({ left: 12, right: 12, top: 6, bottom: 6 }).backgroundColor('#88000000').borderRadius(16)
          }
        }.width('100%').padding({ left: 14, right: 14, top: 12 })
      }.width('100%').height('100%')
    }.hideTitleBar(true).backgroundColor(Color.Black)
  }
}
