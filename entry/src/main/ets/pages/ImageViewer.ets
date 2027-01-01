import { common } from '@kit.AbilityKit';
import { ImageStore } from '../store/ImageStore';
import { exportImage } from '../storage/ImageExport';
import type { ChatMessage } from 'yhclient';
import { ChatImage } from '../components/ChatImage';
import { MessageStore, messageKey } from '../store/MessageStore';
import type { Sticker } from '../store/Stickers';

export interface ViewerPhoto {
  key: string;
  imageUrl: string;
  sticker?: Sticker;
}

@ComponentV2
export struct ImageViewer {
  @Require @Param store: MessageStore;
  @Require @Param initialKey: string;
  @Param gallery: ViewerPhoto[] | undefined = undefined;
  @Param canSend: boolean = false;
  @Event onSend: (sticker: Sticker) => void = () => {};
  @Event onClose: () => void = () => {};
  @Consumer() images: ImageStore = new ImageStore();
  @Consumer() statusInset: number = 0;
  @Consumer() navigationInset: number = 0;
  @Local busy: boolean = false;
  private active: boolean = false;
  @Local selected: string = '';
  @Local zoom: number = 1;
  @Local dx: number = 0;
  @Local dy: number = 0;
  @Local zoomCenterX: number = 0;
  @Local zoomCenterY: number = 0;
  private startZoom: number = 1;
  private startX: number = 0;
  private startY: number = 0;
  private panVelocityX: number = 0;
  private panVelocityY: number = 0;
  private viewportWidth: number = 0;
  private viewportHeight: number = 0;

  @Computed
  get photos(): ViewerPhoto[] {
    return this.gallery ?? this.store.items.filter((item: ChatMessage) =>
      !!item.imageUrl && !item.recalled && item.position !== 'center')
      .map((item: ChatMessage): ViewerPhoto => { return { key: messageKey(item), imageUrl: item.imageUrl ?? '' }; });
  }

  @Computed
  get currentIndex(): number {
    return this.photos.findIndex((item: ViewerPhoto) => item.key === (this.selected || this.initialKey));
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

  aboutToAppear(): void {
    this.active = true;
  }

  aboutToDisappear(): void {
    this.active = false;
  }

  private async exportCurrent(share: boolean): Promise<void> {
    const url = this.photos[this.currentIndex]?.imageUrl;
    if (!url || this.busy) {
      return;
    }
    this.busy = true;
    const ui = this.getUIContext();
    const context = ui.getHostContext() as common.UIAbilityContext;
    const current = (): boolean => this.active && this.photos[this.currentIndex]?.imageUrl === url;
    try {
      const uri = await this.images.uri(context.cacheDir, url, true);
      if (!uri) {
        throw new Error('图片加载失败');
      }
      if (current() && await exportImage(context, uri, share, current) && !share && this.active) {
        ui.getPromptAction().showToast({ message: '已保存到相册' });
      }
    } catch (error) {
      if (current()) {
        ui.getPromptAction().showToast({ message: share ? '无法分享图片' : '未保存图片' });
      }
    } finally {
      this.busy = false;
    }
  }

  @Builder
  photo(index: number, url: string) {
    Stack() {
      ChatImage({ url: url })
        .scale({ x: index === this.currentIndex ? this.zoom : 1, y: index === this.currentIndex ? this.zoom : 1,
          centerX: this.zoomCenterX, centerY: this.zoomCenterY })
        .translate({ x: index === this.currentIndex ? this.dx : 0, y: index === this.currentIndex ? this.dy : 0 })
    }.width('100%').height('100%').clip(true)
    .onAreaChange((oldArea: Area, area: Area) => {
      this.viewportWidth = Number(area.width);
      this.viewportHeight = Number(area.height);
      this.zoomCenterX = this.viewportWidth / 2;
      this.zoomCenterY = this.viewportHeight / 2;
      this.setZoom(this.zoom);
    })
    .parallelGesture(GestureGroup(GestureMode.Exclusive,
      PinchGesture().onActionStart(() => { this.startZoom = this.zoom; })
        .onActionUpdate((event: GestureEvent) => {
          this.zoomCenterX = event.pinchCenterX;
          this.zoomCenterY = event.pinchCenterY;
          this.setZoom(this.startZoom * event.scale);
        })
        .onActionEnd(() => {
          if (this.zoom < 1.05) {
            this.getUIContext().animateTo({ duration: 180, curve: Curve.EaseOut }, () => {
              this.setZoom(1);
            });
          }
        }),
      PanGesture().tag('photoPan').onActionStart(() => {
        this.startX = this.dx;
        this.startY = this.dy;
        this.panVelocityX = 0;
        this.panVelocityY = 0;
      }).onActionUpdate((event: GestureEvent) => {
        if (this.zoom > 1) {
          this.dx = this.limit(this.startX + event.offsetX, this.viewportWidth);
          this.dy = this.limit(this.startY + event.offsetY, this.viewportHeight);
          this.panVelocityX = event.velocityX;
          this.panVelocityY = event.velocityY;
        }
      }).onActionEnd(() => {
        if (this.zoom <= 1 || (!this.panVelocityX && !this.panVelocityY)) {
          return;
        }
        const inertiaX = Math.max(-180, Math.min(180, this.panVelocityX * 0.12));
        const inertiaY = Math.max(-180, Math.min(180, this.panVelocityY * 0.12));
        this.getUIContext().animateTo({ duration: 260, curve: Curve.EaseOut }, () => {
          this.dx = this.limit(this.dx + inertiaX, this.viewportWidth);
          this.dy = this.limit(this.dy + inertiaY, this.viewportHeight);
        });
      }),
      TapGesture({ count: 2 }).onAction(() => {
        this.getUIContext().animateTo({ duration: 180, curve: Curve.EaseOut }, () => {
          this.setZoom(this.zoom > 1 ? 1 : 2.5);
        });
      }),
      TapGesture().onAction(() => { this.onClose(); })
    ))
    .onGestureJudgeBegin((info: GestureInfo) => {
      // Reject before recognition so the parent Swiper owns the entire drag at fit scale.
      return info.tag === 'photoPan' && this.zoom <= 1 ? GestureJudgeResult.REJECT : GestureJudgeResult.CONTINUE;
    })
  }

  build() {
    Stack({ alignContent: Alignment.Top }) {
      if (this.currentIndex >= 0) {
        Swiper() {
          Repeat<ViewerPhoto>(this.photos)
            .each((row: RepeatItem<ViewerPhoto>) => {
              this.photo(row.index, row.item.imageUrl)
            })
            .key((item: ViewerPhoto) => item.key)
            .virtualScroll()
        }.width('100%').height('100%').index(this.currentIndex)
        .geometryTransition('photo:' + (this.selected || this.initialKey)).transition(TransitionEffect.OPACITY)
        .loop(false).indicator(false).cachedCount(1).itemSpace(12).duration(260)
        .disableSwipe(this.zoom > 1)
        .onChange((index: number) => {
          const next = this.photos[index];
          if (next && index !== this.currentIndex) {
            this.setZoom(1);
            this.zoomCenterX = 0;
            this.zoomCenterY = 0;
            this.selected = next.key;
          }
        })
        Row({ space: 12 }) {
          Button({ type: ButtonType.Circle }) {
            SymbolGlyph($r('sys.symbol.download')).fontSize(21).fontColor([Color.White])
          }.width(42).height(42).padding(0).backgroundColor('#99000000').accessibilityText('保存到相册')
          .onClick(() => { this.exportCurrent(false); })
          Button({ type: ButtonType.Circle }) {
            SymbolGlyph($r('sys.symbol.share')).fontSize(21).fontColor([Color.White])
          }.width(42).height(42).padding(0).backgroundColor('#99000000').accessibilityText('分享图片')
          .onClick(() => { this.exportCurrent(true); })
          if (this.gallery) {
            Button('发送').height(42).backgroundColor($r('app.color.accent_solid')).fontColor(Color.White)
              .enabled(this.canSend).onClick(() => {
                const sticker = this.photos[this.currentIndex]?.sticker;
                if (sticker && this.canSend) {
                  this.onSend(sticker);
                }
              })
          }
        }.position({ right: 16, bottom: this.navigationInset + 20 }).enabled(!this.busy)
      } else {
        Text('图片已不可用').fontColor(Color.White).textAlign(TextAlign.Center).width('100%').height('100%')
      }
      Row() {
        Button({ type: ButtonType.Circle }) {
          SymbolGlyph($r('sys.symbol.xmark')).fontSize(19).fontColor([Color.White])
        }.width(40).height(40).padding(0).backgroundColor('#88000000').accessibilityText('关闭图片')
        .onClick(() => { this.onClose(); })
        if (this.gallery) {
          Text(this.photos[this.currentIndex]?.sticker?.name ?? '').layoutWeight(1).fontColor(Color.White)
            .fontSize(16).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis }).margin({ left: 12, right: 12 })
        } else {
          Blank()
        }
        if (this.currentIndex >= 0) {
          Text(`${this.currentIndex + 1} / ${this.photos.length}`).fontColor(Color.White).fontSize(14)
            .padding({ left: 12, right: 12, top: 6, bottom: 6 }).backgroundColor('#88000000').borderRadius(16)
        }
      }.width('100%').padding({ left: 14, right: 14, top: this.statusInset + 12 })
    }.width('100%').height('100%').backgroundColor(Color.Black)
    .transition(TransitionEffect.OPACITY)
  }
}
