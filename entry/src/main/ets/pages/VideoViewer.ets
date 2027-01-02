import { curves, display, UIUtils, window } from '@kit.ArkUI';
import { KeyCode } from '@kit.InputKit';
import type { ChatMessage } from 'yhclient';
import { Motion } from '../components/Motion';
import { RowFrame } from '../components/RowFrame';
import { messageKey } from '../store/MessageStore';
import { cardBounds, VideoBounds, videoPoster, VideoSession, videoUrl } from '../store/VideoSession';
import { common } from '@kit.AbilityKit';
import { ChatImage } from '../components/ChatImage';
import { exportVideo } from '../storage/ImageExport';
import { media } from '@kit.MediaKit';
import { HostConfig } from 'yhclient';

export function videoTime(seconds: number): string {
  const minutes = Math.floor(seconds / 60);
  return minutes.toString().padStart(2, '0') + ':' + Math.floor(seconds % 60).toString().padStart(2, '0');
}

@ComponentV2
export struct VideoViewer {
  @Require @Param video: VideoSession;
  @Local expanded: boolean = false;
  @Local settled: boolean = false;
  @Local bounds: VideoBounds = new VideoBounds(0, 0, 180, 120);
  @Local viewWidth: number = 0;
  @Local viewHeight: number = 0;
  @Local creaseTop: number = 0;
  @Local creaseBottom: number = 0;
  @Local listing: boolean = false;
  @Local clips: ChatMessage[] = [];
  private closing: boolean = false;
  private foldable: boolean = false;
  private host?: window.Window;
  private previousOrientation?: window.Orientation;
  private readonly foldChanged = (): void => { this.measureFold(); };

  @Computed
  get url(): string {
    return this.video.item ? videoUrl(this.video.item) : '';
  }

  @Computed
  get poster(): string {
    return this.video.item ? videoPoster(this.video.item) : '';
  }

  @Computed
  get sideList(): boolean {
    return !this.creaseTop && this.viewWidth >= 600 && (this.viewWidth > this.viewHeight || this.viewWidth >= 840);
  }

  @Computed
  get listWidth(): number {
    return this.sideList && this.listing ? Math.min(400, this.viewWidth * 0.36) : 0;
  }

  @Computed
  get listHeight(): number {
    if (!this.listing || this.sideList) { return 0; }
    return this.creaseTop ? Math.max(0, this.viewHeight - this.creaseBottom - 132 - this.bottomInset) :
      Math.min(360, this.viewHeight * 0.38);
  }

  private measureFold(): void {
    let top = 0;
    let bottom = 0;
    if (this.host && this.foldable && this.viewWidth > this.viewHeight) {
      const state = display.getFoldStatus();
      const half = state === display.FoldStatus.FOLD_STATUS_HALF_FOLDED ||
        state === display.FoldStatus.FOLD_STATUS_HALF_FOLDED_WITH_SECOND_EXPANDED ||
        state === display.FoldStatus.FOLD_STATUS_HALF_FOLDED_WITH_SECOND_HALF_FOLDED ||
        state === display.FoldStatus.FOLD_STATUS_EXPANDED_WITH_SECOND_HALF_FOLDED ||
        state === display.FoldStatus.FOLD_STATUS_FOLDED_WITH_SECOND_HALF_FOLDED;
      if (half) {
        const ui = this.getUIContext();
        const win = this.host.getWindowProperties().windowRect;
        const creases = display.getCurrentFoldCreaseRegion().creaseRects;
        const second = state === display.FoldStatus.FOLD_STATUS_EXPANDED_WITH_SECOND_HALF_FOLDED ||
          state === display.FoldStatus.FOLD_STATUS_FOLDED_WITH_SECOND_HALF_FOLDED;
        const rect = creases[second ? creases.length - 1 : 0];
        if (rect) {
          const horizontal = rect.width >= rect.height;
          const start = horizontal ? rect.top : rect.left;
          const depth = horizontal ? rect.height : rect.width;
          const offset = !horizontal && display.getDefaultDisplaySync().rotation === 3 ?
            display.getDefaultDisplaySync().height - start - depth : start;
          const y = ui.px2vp(offset - win.top);
          if (y > 0 && y + ui.px2vp(depth) < this.viewHeight) {
            top = y - 8;
            bottom = y + ui.px2vp(depth) + 8;
          }
        }
      }
    }
    this.creaseTop = top;
    this.creaseBottom = bottom;
  }

  aboutToAppear(): void {
    this.bounds = this.video.bounds;
    this.video.onKey = (event: KeyEvent) => this.handleKey(event);
    this.video.back = () => {
      if (this.listing) { this.listing = false; } else { this.close(); }
    };
    this.host = window.findWindow(this.getUIContext().getWindowName() ?? '');
    this.previousOrientation = this.host.getPreferredOrientation();
    this.foldable = display.isFoldable();
    if (this.foldable) { display.on('foldStatusChange', this.foldChanged); }
  }

  @Local pull: number = 0;

  @Computed
  get pullProgress(): number {
    return Math.min(1, this.pull / Math.max(1, this.viewHeight * 0.45));
  }

  private finishPull(velocity: number, cancelled: boolean): void {
    if (!this.pull || this.closing) { return; }
    if (!cancelled && (this.pull >= Math.min(112, this.viewHeight * 0.18) ||
      (this.pull >= 24 && velocity > 900))) {
      this.close();
      return;
    }
    this.getUIContext().animateTo({ duration: 200, curve: Curve.EaseOut }, () => {
      UIUtils.applySync(() => { this.pull = 0; });
    });
  }

  private expand(): void {
    const ui = this.getUIContext();
    ui.postFrameCallback(new RowFrame(() => {
      if (!this.active || this.closing) { return; }
      ui.animateTo({ duration: 320, curve: curves.cubicBezierCurve(0.2, 0, 0.2, 1), onFinish: () => {
        if (this.active && !this.closing) {
          this.host?.setPreferredOrientation(window.Orientation.AUTO_ROTATION_RESTRICTED).catch(() => {});
          ui.animateTo({ duration: 140 }, () => { this.settled = true; });
        }
      } }, () => { UIUtils.applySync(() => { this.expanded = true; }); });
    }));
  }

  private close(forward?: ChatMessage): void {
    if (this.closing) { return; }
    this.closing = true;
    const ui = this.getUIContext();
    this.bounds = cardBounds(ui, this.video.origin) ?? this.bounds;
    ui.animateTo({ duration: 260, curve: Curve.EaseInOut, onFinish: () => {
      if (this.active) { this.video.dismiss(forward); }
    } }, () => {
      UIUtils.applySync(() => {
        this.pull = 0;
        this.settled = false;
        this.listing = false;
        this.expanded = false;
      });
    });
  }

  private toggleList(): void {
    if (!this.listing && !this.clips.length && this.video.store) {
      this.clips = this.video.store.items.filter((item: ChatMessage) => !!videoUrl(item));
    }
    this.listing = !this.listing;
  }

  private selectClip(item: ChatMessage): void {
    this.listing = false;
    const row = this.video.store?.find(item.msgId);
    if (row && videoUrl(row) && row.msgId !== this.video.item?.msgId) {
      this.video.item = row;
      this.open(videoUrl(row));
    }
  }

  private handleKey(event: KeyEvent): boolean {
    if (event.keyCode !== KeyCode.KEYCODE_SPACE) { return false; }
    if (event.type === KeyType.Up && (this.state === 'playing' || this.state === 'paused' || this.state === 'completed')) {
      this.toggle();
    }
    return true;
  }
  @Consumer() statusInset: number = 0;
  @Local rendered: boolean = false;
  @Local saving: boolean = false;
  private active: boolean = true;
  @Consumer() bottomInset: number = 0;
  private surface: XComponentController = new XComponentController();
  private player?: media.AVPlayer;
  private generation: number = 0;
  private seeking: boolean = false;
  @Local state: string = 'loading';
  @Local duration: number = 0;
  @Local elapsedMs: number = 0;

  aboutToDisappear(): void {
    this.active = false;
    if (this.previousOrientation !== undefined) {
      this.host?.setPreferredOrientation(this.previousOrientation).catch(() => {});
    }
    if (this.foldable) { display.off('foldStatusChange', this.foldChanged); }
    this.release();
  }

  private release(): void {
    this.generation++;
    const player = this.player;
    this.player = undefined;
    player?.release();
  }

  private async open(url: string = this.url): Promise<void> {
    this.release();
    const version = this.generation;
    this.state = 'loading';
    this.elapsedMs = 0;
    this.duration = 0;
    this.seeking = false;
    this.rendered = false;
    try {
      const player = await media.createAVPlayer();
      if (version !== this.generation) {
        await player?.release();
        return;
      }
      const source = media.createMediaSourceWithUrl(url, { 'Referer': HostConfig.CDN_REFERER });
      this.player = player;
      if (!player || !source) {
        this.state = 'error';
        return;
      }
      player.on('error', () => {
        if (this.player === player) { this.state = 'error'; }
      });
      player.on('startRenderFrame', () => {
        if (this.player === player) {
          this.getUIContext().animateTo({ duration: 150 }, () => { this.rendered = true; });
        }
      });
      player.on('timeUpdate', (ms: number) => {
        if (this.player === player && !this.seeking) { this.elapsedMs = ms; }
      });
      player.on('stateChange', async (state: string) => {
        if (this.player !== player) { return; }
        this.state = state;
        try {
          if (state === 'initialized') {
            player.surfaceId = this.surface.getXComponentSurfaceId();
            await player.prepare();
          } else if (state === 'prepared') {
            this.duration = player.duration;
            await player.play();
          }
        } catch (_) {
          if (this.player === player) { this.state = 'error'; }
        }
      });
      await player.setMediaSource(source);
    } catch (_) {
      if (version === this.generation) { this.state = 'error'; }
    }
  }

  private async toggle(): Promise<void> {
    const player = this.player;
    if (!player) { return; }
    try {
      if (this.state === 'playing') {
        await player.pause();
      } else {
        await player.play();
      }
    } catch (_) {
      if (this.player === player) { this.state = 'error'; }
    }
  }

  private async saveVideo(share: boolean): Promise<void> {
    const ui = this.getUIContext();
    const context = ui.getHostContext() as common.UIAbilityContext;
    this.saving = true;
    try {
      if (await exportVideo(context, this.url, () => this.active, share) && !share) {
        ui.getPromptAction().showToast({ message: '视频已保存到相册' });
      }
    } catch (_) {
      if (this.active) { ui.getPromptAction().showToast({ message: share ? '分享视频失败，请重试' : '保存视频失败，请重试' }); }
    } finally {
      this.saving = false;
    }
  }

  @Builder
  control(icon: Resource, label: string, action: () => void) {
    Button({ type: ButtonType.Circle }) {
      SymbolGlyph(icon).fontSize(21).fontColor([Color.White])
    }.width(44).height(44).backgroundColor('#28FFFFFF').accessibilityText(label).onClick(action)
  }

  @Builder
  shareMenu() {
    Menu() {
      MenuItem({ content: '分享视频' }).onClick(() => { this.saveVideo(true); })
      MenuItem({ content: '转发到会话' }).onClick(() => {
        const item = this.video.store?.find(this.video.item?.msgId ?? '');
        if (item && !item.recalled) { this.close(item); }
      })
    }
  }

  @Builder
  controls() {
    Column({ space: 4 }) {
      if (this.state === 'playing' || this.state === 'paused' || this.state === 'completed') {
        Text(videoTime(this.elapsedMs / 1000) + ' / ' + videoTime(this.duration / 1000))
          .fontColor(Color.White).fontSize(13).fontWeight(FontWeight.Medium).margin({ left: 64 })
        Row({ space: 10 }) {
          Button({ type: ButtonType.Circle }) {
            if (this.state === 'playing') {
              Row({ space: 5 }) {
                Rect().width(5).height(20).radius(1.5).fill(Color.White)
                Rect().width(5).height(20).radius(1.5).fill(Color.White)
              }
            } else {
              SymbolGlyph($r('sys.symbol.play_fill')).fontSize(22).fontColor([Color.White])
            }
          }.width(44).height(44).backgroundColor('#55000000')
          .accessibilityText(this.state === 'playing' ? '暂停' : this.state === 'completed' ? '重播' : '播放')
          .onClick(() => { this.toggle(); })
          Slider({ style: SliderStyle.OutSet, value: this.elapsedMs, min: 0, max: Math.max(1, this.duration) })
            .layoutWeight(1).height(44).trackColor('#55FFFFFF').selectedColor(Color.White).blockColor(Color.White)
            .accessibilityText('播放进度')
            .onChange((value: number, mode: SliderChangeMode) => {
              this.elapsedMs = value;
              this.seeking = mode === SliderChangeMode.Begin || mode === SliderChangeMode.Moving;
              if (!this.seeking) { this.player?.seek(Math.floor(value), media.SeekMode.SEEK_CLOSEST); }
            })
        }.width('100%')
      }
      Row({ space: 8 }) {
        Button(this.listing ? '收起' : '选集').fontSize(14).fontColor(Color.White).backgroundColor('#28FFFFFF')
          .onClick(() => { this.toggleList(); })
        Blank()
        if (this.saving) {
          LoadingProgress().width(44).height(44).color(Color.White).accessibilityText('正在处理视频')
        } else {
          this.control($r('sys.symbol.download'), '保存视频', () => { this.saveVideo(false); })
          Button({ type: ButtonType.Circle }) {
            SymbolGlyph($r('sys.symbol.share')).fontSize(21).fontColor([Color.White])
          }.width(44).height(44).backgroundColor('#28FFFFFF').accessibilityText('分享或转发视频')
          .bindMenu(this.shareMenu())
        }
        this.control($r('sys.symbol.xmark'), '关闭视频', () => { this.close(); })
      }.width('100%')
    }.width('100%').alignItems(HorizontalAlign.Start)
    .padding({ left: 16, right: 16, top: 16, bottom: this.bottomInset + 8 })
    .linearGradient({ angle: 180, colors: [['#00000000', 0], ['#99000000', 0.45], ['#CC000000', 1]] })
    .opacity(1 - this.pullProgress).zIndex(2).transition(TransitionEffect.OPACITY)
  }

  @Builder
  playlist() {
    List({ space: 8 }) {
      Repeat<ChatMessage>(this.clips)
        .each((row: RepeatItem<ChatMessage>) => {
          ListItem() {
            Row({ space: 10 }) {
              Stack() {
                if (videoPoster(row.item)) {
                  ChatImage({ url: videoPoster(row.item), thumbnail: true }).hitTestBehavior(HitTestMode.None)
                }
              }.width(76).height(50).borderRadius(8).clip(true).backgroundColor('#242424')
              Column({ space: 4 }) {
                Text(row.item.nickname).fontColor(Color.White).fontSize(14).maxLines(1)
                Text((this.video.item?.msgId === row.item.msgId ? '正在播放 · ' : '') +
                  videoTime(row.item.content?.videoDuration ?? 0)).fontColor('#CCFFFFFF').fontSize(12)
              }.alignItems(HorizontalAlign.Start).layoutWeight(1)
            }.width('100%').padding(8).borderRadius(12)
            .backgroundColor(this.video.item?.msgId === row.item.msgId ? '#33FFFFFF' : Color.Transparent)
            .onClick(() => { this.selectClip(row.item); })
          }
        }).key((item: ChatMessage) => messageKey(item)).virtualScroll()
    }.lanes(this.sideList ? 1 : this.viewWidth >= 840 ? 3 : this.viewWidth >= 600 ? 2 : 1)
    .width(this.sideList ? this.listWidth : '100%').height(this.sideList ? '100%' : this.listHeight)
    .padding({ left: 8, right: 8, top: this.sideList ? this.statusInset : 4, bottom: this.bottomInset })
    .backgroundColor('#151515').position({ right: 0, bottom: 0 })
  }

  build() {
    Stack({ alignContent: Alignment.TopStart }) {
      Stack().width('100%').height('100%').backgroundColor(Color.Black)
        .opacity(this.expanded ? 1 - this.pullProgress : 0)
      // Keep the texture, poster and controls in one clipped container throughout the morph.
      Stack({ alignContent: Alignment.BottomStart }) {
        Stack() {
          XComponent({ id: 'chat-video', type: XComponentType.TEXTURE, controller: this.surface })
            .width('100%').height('100%').onLoad(() => { this.open(); })
          if ((!this.rendered || !this.settled) && this.poster) {
            ChatImage({ url: this.poster, preview: true }).hitTestBehavior(HitTestMode.None)
              .transition(TransitionEffect.OPACITY)
          }
          if (this.state === 'error') {
            Button('视频加载失败，点击重试').onClick(() => { this.open(); })
          } else if (!this.rendered && this.settled) {
            LoadingProgress().color(Color.White).width(36).height(36)
          }
        }.width('100%').height(this.creaseTop && this.expanded ? this.creaseTop : '100%')
        .position({ left: 0, top: 0 })
        .gesture(PanGesture({ direction: PanDirection.Vertical, distance: 10 })
          .onActionUpdate((event: GestureEvent) => {
            if (this.expanded && !this.closing) { this.pull = Math.max(0, event.offsetY); }
          })
          .onActionEnd((event: GestureEvent) => { this.finishPull(event.velocityY, false); })
          .onActionCancel(() => { this.finishPull(0, true); }))
        if (this.expanded) {
          this.controls()
        }
      }.width(this.expanded ? this.viewWidth - this.listWidth : this.bounds.width)
      .height(this.expanded ? this.viewHeight - this.listHeight : this.bounds.height)
      .position({ x: this.expanded ? 0 : this.bounds.x, y: this.expanded ? 0 : this.bounds.y })
      .backgroundColor(Color.Black).borderRadius(this.expanded ? this.pullProgress * Motion.field : Motion.field).clip(true)
      .scale({ x: 1 - 0.28 * this.pullProgress, y: 1 - 0.28 * this.pullProgress })
      .translate({ y: this.pull })
      if (this.listing) { this.playlist() }
    }.width('100%').height('100%')
    .focusable(true).defaultFocus(true)
    .onAreaChange((_old: Area, area: Area) => {
      const first = this.viewWidth === 0;
      this.viewWidth = Number(area.width);
      this.viewHeight = Number(area.height);
      this.measureFold();
      if (first && this.viewWidth > 0) { this.expand(); }
    })
  }
}
