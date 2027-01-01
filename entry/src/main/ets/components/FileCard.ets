import type { common } from '@kit.AbilityKit';
import { Motion } from './Motion';
import { FileDownloadStatus, fileKindColor, fileKindLabel, fileTransfer, formatFileSize } from '../store/FileTransfer';
import type { FileInfo, FileTransferTask } from '../store/FileTransfer';

@ComponentV2
export struct FileCard {
  @Require @Param info: FileInfo;
  @Require @Param task: FileTransferTask;
  @Param mine: boolean = false;

  @Computed
  get meta(): string {
    const size = formatFileSize(this.info.size > 0 ? this.info.size : this.task.total);
    const label = fileKindLabel(this.info.kind, this.info.ext);
    return size ? label + ' · ' + size : label;
  }

  @Computed
  get showRing(): boolean {
    return this.task.status === FileDownloadStatus.Downloading || this.task.status === FileDownloadStatus.Paused;
  }

  @Computed
  get actionLabel(): string {
    if (this.task.saving) {
      return '正在保存';
    }
    switch (this.task.status) {
      case FileDownloadStatus.Downloading: return '暂停下载 ' + this.info.name;
      case FileDownloadStatus.Paused: return '继续下载 ' + this.info.name;
      case FileDownloadStatus.Completed: return (this.task.readySize ? '保存到下载目录 ' : '打开 ') + this.info.name;
      case FileDownloadStatus.Failed: return '重试下载 ' + this.info.name;
      default: return '下载 ' + this.info.name;
    }
  }

  @Computed
  get stateText(): string {
    if (this.task.saving) {
      return '正在保存';
    }
    switch (this.task.status) {
      case FileDownloadStatus.Downloading: return this.task.percent + '%';
      case FileDownloadStatus.Paused: return '已暂停';
      case FileDownloadStatus.Completed: return this.task.readySize ? '保存到下载' : '已下载';
      default: return '';
    }
  }

  @Builder
  badge() {
    Stack() {
      Text(fileKindLabel(this.info.kind, this.info.ext))
        .fontSize(10).fontWeight(FontWeight.Bold).fontColor(Color.White)
        .maxLines(1).maxFontScale(1.1).textOverflow({ overflow: TextOverflow.Ellipsis })
        .padding({ left: 3, right: 3 })
    }
    .width(42).height(42).borderRadius(11).clip(true)
    .backgroundColor(fileKindColor(this.info.kind))
    .accessibilityText(this.info.ext ? this.info.ext.toUpperCase() + ' 文件' : '文件')
  }

  @Builder
  action() {
    Stack() {
      if (this.showRing) {
        Progress({ value: this.task.percent, total: 100, type: ProgressType.Ring })
          .width(36).height(36)
          .color($r('app.color.accent_solid'))
          .backgroundColor($r('app.color.skeleton'))
          .style({ strokeWidth: 3 })
      }
      Button({ type: ButtonType.Circle }) {
        if (this.task.status === FileDownloadStatus.Completed) {
          SymbolGlyph($r('sys.symbol.checkmark')).fontSize(16).fontWeight(FontWeight.Bold).fontColor([Color.White])
        } else if (this.task.status === FileDownloadStatus.Failed) {
          SymbolGlyph($r('sys.symbol.arrow_clockwise')).fontSize(15).fontWeight(FontWeight.Bold).fontColor([Color.White])
        } else if (this.task.status === FileDownloadStatus.Downloading) {
          Text('Ⅱ').fontSize(12).fontWeight(FontWeight.Bold).fontColor(Color.White)
        } else if (this.task.status === FileDownloadStatus.Paused) {
          Text('▶').fontSize(11).fontColor(Color.White)
        } else {
          SymbolGlyph($r('sys.symbol.arrow_down')).fontSize(17).fontWeight(FontWeight.Bold).fontColor([Color.White])
        }
      }
      .width(26).height(26).padding(0)
      .backgroundColor($r('app.color.accent_solid'))
      .hitTestBehavior(HitTestMode.None)
    }
    .width(38).height(38)
  }

  build() {
    Row({ space: 10 }) {
      this.badge()
      Column({ space: 3 }) {
        Text(this.info.name)
          .fontSize(14).fontWeight(FontWeight.Medium).lineHeight('19fp')
          .fontColor($r('sys.color.ohos_id_color_text_primary'))
          .maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis })
        Row({ space: 5 }) {
          Text(this.meta).fontSize(Motion.caption)
            .fontColor($r('sys.color.ohos_id_color_text_secondary'))
            .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
          if (this.stateText) {
            Text(this.stateText).fontSize(Motion.caption)
              .fontColor(this.task.status === FileDownloadStatus.Completed ?
                $r('app.color.accent_solid') : $r('sys.color.ohos_id_color_text_secondary'))
              .maxLines(1)
          }
        }.alignItems(VerticalAlign.Center)
        if (this.task.status === FileDownloadStatus.Completed && !this.task.readySize) {
          Text(this.task.path.split('/').slice(-3).join('/')).fontSize(11).opacity(0.7)
            .maxLines(2).textOverflow({ overflow: TextOverflow.Ellipsis })
        }
        if (this.task.error) {
          Text(this.task.error).fontSize(11)
            .fontColor($r('sys.color.ohos_id_color_warning'))
            .maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
        }
      }
      .layoutWeight(1).alignItems(HorizontalAlign.Start)
      this.action()
    }
    .width(228).padding(10).borderRadius(14)
    .backgroundColor(this.mine ? $r('app.color.accent_soft') : $r('app.color.profile_card'))
    .alignItems(VerticalAlign.Center)
    .accessibilityGroup(true).accessibilityText(this.actionLabel)
    .onClick(() => {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      fileTransfer.toggle(this.task, context);
    })
  }
}
