import { image } from '@kit.ImageKit';
import { fileIo as fs } from '@kit.CoreFileKit';
import { media } from '@kit.MediaKit';
import { AttachmentType } from 'yhclient';
import { PendingMessage } from '../store/MessageStore';

@ComponentV2
export struct UploadPreview {
  @Require @Param pending: PendingMessage;
  @Param failed: boolean = false;
  @Local frame?: image.PixelMap;
  private active: boolean = false;

  aboutToAppear(): void {
    this.active = true;
    if (this.pending.row.contentType === AttachmentType.Video) {
      this.loadFrame();
    }
  }

  aboutToDisappear(): void {
    this.active = false;
    this.frame = undefined;
  }

  private async loadFrame(): Promise<void> {
    try {
      const file = await fs.open(this.pending.uri, fs.OpenMode.READ_ONLY);
      try {
        const generator = await media.createAVImageGenerator();
        if (generator) {
          try {
            generator.fdSrc = { fd: file.fd };
            const frame = await generator.fetchFrameByTime(0, media.AVImageQueryOptions.AV_IMAGE_QUERY_CLOSEST_SYNC,
              { width: 480, height: 480 });
            if (this.active) {
              this.frame = frame;
            }
          } finally {
            await generator.release();
          }
        }
      } finally {
        await fs.close(file);
      }
    } catch (_) {
      // The filename remains visible for unsupported video codecs.
    }
  }

  build() {
    Stack() {
      if (this.pending.row.contentType === AttachmentType.Image) {
        Image(this.pending.uri).width('100%').height('100%').objectFit(ImageFit.Cover).draggable(false)
      } else if (this.frame) {
        Image(this.frame).width('100%').height('100%').objectFit(ImageFit.Cover).draggable(false)
      } else {
        Column() {
          Text(this.pending.row.text).fontSize(13).fontColor(Color.White).maxLines(1)
            .textOverflow({ overflow: TextOverflow.Ellipsis }).padding(8)
        }.width('100%').height('100%').justifyContent(FlexAlign.End)
      }
      Stack() {
        if (this.failed) {
          Text('未确认').fontSize(13).fontColor(Color.White)
        } else if (this.pending.percent < 0) {
          LoadingProgress().width(42).height(42).color(Color.White)
        } else {
          Progress({ value: this.pending.percent, total: 100, type: ProgressType.Ring })
            .width(50).height(50).color(Color.White).backgroundColor('#55FFFFFF').style({ strokeWidth: 4 })
          Text(this.pending.percent === 100 ? '确认中' : this.pending.percent + '%')
            .fontSize(11).fontColor(Color.White).fontWeight(FontWeight.Medium)
        }
      }.width('100%').height('100%').backgroundColor('#66000000')
    }.width(Math.min(170, 196 * this.pending.aspect))
    .height(this.pending.row.contentType === AttachmentType.File ? 110 : Math.min(196, 170 / this.pending.aspect))
    .backgroundColor($r('app.color.accent_solid')).borderRadius(10).clip(true)
  }
}
