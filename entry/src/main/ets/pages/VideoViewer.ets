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
  @Consumer() statusInset: number = 0;
  @Consumer() bottomInset: number = 0;
  private surface: XComponentController = new XComponentController();
  private player?: media.AVPlayer;
  private generation: number = 0;
  private seeking: boolean = false;
  @Local state: string = 'loading';
  @Local duration: number = 0;
  @Local elapsedMs: number = 0;

  aboutToDisappear(): void {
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

  build() {
    Stack() {
      XComponent({ id: 'chat-video', type: XComponentType.SURFACE, controller: this.surface })
        .width('100%').height('100%').onLoad(() => { this.open(); })
      if (this.state === 'error') {
        Button('视频加载失败，点击重试').onClick(() => { this.open(); })
      } else if (this.state === 'playing' || this.state === 'paused' || this.state === 'completed') {
        Row({ space: 8 }) {
          Button(this.state === 'playing' ? '暂停' : this.state === 'completed' ? '重播' : '播放')
            .fontSize(14).backgroundColor(Color.Transparent).onClick(() => { this.toggle(); })
          Text(videoTime(this.elapsedMs / 1000)).fontColor(Color.White).fontSize(12)
          Slider({ value: this.elapsedMs, min: 0, max: Math.max(1, this.duration) }).layoutWeight(1)
            .onChange((value: number, mode: SliderChangeMode) => {
              this.elapsedMs = value;
              this.seeking = mode === SliderChangeMode.Begin || mode === SliderChangeMode.Moving;
              if (!this.seeking) { this.player?.seek(Math.floor(value), media.SeekMode.SEEK_CLOSEST); }
            })
          Text(videoTime(this.duration / 1000)).fontColor(Color.White).fontSize(12)
        }.width('100%').padding({ left: 4, right: 16, top: 12, bottom: this.bottomInset + 12 })
        .backgroundColor('#80000000').position({ left: 0, bottom: 0 })
      } else {
        LoadingProgress().color(Color.White).width(36).height(36)
      }
      Button({ type: ButtonType.Circle }) {
        SymbolGlyph($r('sys.symbol.xmark')).fontSize(19).fontColor([Color.White])
      }.width(42).height(42).backgroundColor('#80000000').accessibilityText('关闭视频')
      .margin({ top: this.statusInset + 8, left: 12 }).position({ left: 0, top: 0 }).onClick(() => { this.onClose(); })
    }.width('100%').height('100%').backgroundColor(Color.Black).onClick(() => { if (this.state === 'playing' || this.state === 'paused') { this.toggle(); } })
  }
}
