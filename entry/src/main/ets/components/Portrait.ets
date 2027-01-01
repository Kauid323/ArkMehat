import { Avatar } from './Avatar';
import { Motion } from './Motion';

@ComponentV2
export struct Portrait {
  @Require @Param name: string;
  @Require @Param url: string;
  @Require @Param avatarSize: number;
  @Require @Param sharedId: string;
  @Local open: boolean = false;

  private toggle(value: boolean): void {
    Motion.expand(this.getUIContext(), () => { this.open = value; });
  }

  @Builder
  detail() {
    Stack() {
      Avatar({ name: this.name, url: this.url, avatarSize: 248 })
        .geometryTransition(this.sharedId).transition(TransitionEffect.OPACITY)
    }.width('100%').height('100%').backgroundColor(Color.Black)
    .transition(TransitionEffect.OPACITY).accessibilityText('关闭头像预览')
    .onClick(() => { this.toggle(false); })
  }

  build() {
    Stack() {
      Avatar({ name: this.name, url: this.url, avatarSize: this.avatarSize })
    }.geometryTransition(this.sharedId, { follow: true }).transition(TransitionEffect.OPACITY)
    .accessibilityGroup(true).accessibilityText('查看' + this.name + '的头像')
    .onClick(() => { this.toggle(true); })
    .bindContentCover(this.open, this.detail(), { modalTransition: ModalTransition.NONE,
      onWillDismiss: () => { this.toggle(false); } })
  }
}
