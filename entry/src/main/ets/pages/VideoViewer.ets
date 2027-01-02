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
  @Require @Param url: string;
  @Event onClose: () => void = () => {};
  @Require @Param videoKey: string;
  @Param poster: string = '';
  @Param canForward: boolean = false;
  @Event onForward: () => void = () => {};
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
    this.release();
  }

  private release(): void {
    this.generation++;
    const player = this.player;
    this.player = undefined;
    player?.release();
  }

  private async open(): Promise<void> {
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
      const source = media.createMediaSourceWithUrl(this.url, { 'Referer': HostConfig.CDN_REFERER });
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

  private async saveVideo(): Promise<void> {
    const ui = this.getUIContext();
    const context = ui.getHostContext() as common.UIAbilityContext;
    this.saving = true;
    try {
      if (await exportVideo(context, this.url, () => this.active)) {
        ui.getPromptAction().showToast({ message: '视频已保存到相册' });
      }
    } catch (_) {
      if (this.active) { ui.getPromptAction().showToast({ message: '保存视频失败，请重试' }); }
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
  controls() {
    Column({ space: 6 }) {
      if (this.state === 'playing' || this.state === 'paused' || this.state === 'completed') {
        Text(videoTime(this.elapsedMs / 1000) + ' / ' + videoTime(this.duration / 1000))
          .fontColor(Color.White).fontSize(13).fontWeight(FontWeight.Medium).margin({ left: 10 })
        Row({ space: 10 }) {
          Slider({ style: SliderStyle.OutSet, value: this.elapsedMs, min: 0, max: Math.max(1, this.duration) })
            .layoutWeight(1).height(44).trackColor('#55FFFFFF').selectedColor(Color.White).blockColor(Color.White)
            .accessibilityText('播放进度')
            .onChange((value: number, mode: SliderChangeMode) => {
              this.elapsedMs = value;
              this.seeking = mode === SliderChangeMode.Begin || mode === SliderChangeMode.Moving;
              if (!this.seeking) { this.player?.seek(Math.floor(value), media.SeekMode.SEEK_CLOSEST); }
            })
          this.control(this.state === 'playing' ? $r('sys.symbol.pause_fill') : $r('sys.symbol.play_fill'),
            this.state === 'playing' ? '暂停' : this.state === 'completed' ? '重播' : '播放', () => { this.toggle(); })
        }.width('100%')
      }
      Row({ space: 12 }) {
        if (this.saving) {
          LoadingProgress().width(44).height(44).color(Color.White).accessibilityText('正在保存视频')
        } else {
          this.control($r('sys.symbol.download'), '保存视频', () => { this.saveVideo(); })
        }
        if (this.canForward) {
          this.control($r('sys.symbol.arrowshape_turn_up_right'), '转发视频', () => { this.onForward(); })
        }
        Blank()
        this.control($r('sys.symbol.xmark'), '关闭视频', () => { this.onClose(); })
      }.width('100%')
    }.width('100%').alignItems(HorizontalAlign.Start)
    .padding({ left: 16, right: 16, top: 32, bottom: this.bottomInset + 12 })
    .linearGradient({ angle: 180, colors: [['#00000000', 0], ['#99000000', 0.45], ['#CC000000', 1]] })
    .position({ left: 0, bottom: 0 }).transition(TransitionEffect.OPACITY)
  }

  build() {
    Stack() {
      XComponent({ id: 'chat-video', type: XComponentType.SURFACE, controller: this.surface })
        .width('100%').height('100%').onLoad(() => { this.open(); })
        .onClick(() => { if (this.state === 'playing' || this.state === 'paused') { this.toggle(); } })
      if (!this.rendered && this.poster) {
        ChatImage({ url: this.poster, preview: true }).hitTestBehavior(HitTestMode.None)
          .transition(TransitionEffect.OPACITY)
      }
      if (this.state === 'error') {
        Button('视频加载失败，点击重试').onClick(() => { this.open(); })
      } else if (!this.rendered) {
        LoadingProgress().color(Color.White).width(36).height(36)
      }
      this.controls()
    }.width('100%').height('100%').backgroundColor(Color.Black).clip(true)
    .geometryTransition('video:' + this.videoKey).transition(TransitionEffect.OPACITY)
  }
}
