import { FrameCallback } from '@kit.ArkUI';

// Let Repeat lay out new rows at their starting offsets before animating to rest.
export class RowFrame extends FrameCallback {
  private readonly play: () => void;

  constructor(play: () => void) {
    super();
    this.play = play;
  }

  onFrame(frameTimeNanos: number): void {
    this.play();
  }
}
