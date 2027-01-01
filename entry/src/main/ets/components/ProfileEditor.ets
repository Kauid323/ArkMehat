import { common } from '@kit.AbilityKit';
import type { SessionScope, UploadSource, UserInfo, UserGetUserDataResultData, UserSaveUserDataRequest } from 'yhclient';
import { AttachmentAction, selectAttachment, Selection, withAttachment } from '../storage/AttachmentPicker';
import { actionError } from '../viewmodel/Actions';
import { Avatar } from './Avatar';
import { Motion } from './Motion';
import { ProfileLocation, RegionPicker } from './RegionPicker';

const GENDERS: string[] = ['男', '女', '其他'];

@ComponentV2
export struct ProfileEditor {
  @Require @Param session: SessionScope;
  @Require @Param user: UserInfo;
  @Event onSaved: () => void = () => {};
  @Event onExpired: () => void = () => {};
  @Event onSaving: (busy: boolean) => void = () => {};
  @Local nickname: string = '';
  @Local picture: Selection | undefined = undefined;
  @Local introduction: string = '';
  @Local gender: number = 0;
  @Local genderIndex: number = 0;
  @Local birthday: number = 0;
  @Local location: ProfileLocation = { province: '', city: '', district: '', locationCode: '' };
  @Local picker: string = '';
  @Local loading: boolean = true;
  @Local saving: boolean = false;
  @Local error: string = '';
  @Local original: UserGetUserDataResultData | undefined = undefined;
  private savedName: string = '';
  private avatarSaved: boolean = false;
  private uploaded: string = '';
  private active: boolean = false;

  aboutToAppear(): void {
    this.active = true;
    this.savedName = this.user.nickname;
    this.nickname = this.savedName;
    this.load();
  }

  aboutToDisappear(): void {
    this.active = false;
  }

  private async load(): Promise<void> {
    this.loading = true;
    this.error = '';
    try {
      const response = await this.session.api.user.getUserData.execute();
      if (!this.active || !this.session.isActive()) {
        return;
      }
      const data: UserGetUserDataResultData = response.data ?? {};
      this.original = data;
      this.introduction = data.introduction ?? '';
      this.gender = data.gender ?? 0;
      this.birthday = data.birthday ?? 0;
      this.location = { province: data.province ?? '', city: data.city ?? '', district: data.district ?? '',
        locationCode: data.locationCode ?? '' };
    } catch (error) {
      this.error = actionError(this.session, error as Error, this.onExpired);
    } finally {
      this.loading = false;
    }
  }

  private async chooseAvatar(): Promise<void> {
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      const selected = await selectAttachment(context, AttachmentAction.Picture);
      if (selected && this.active) {
        this.picture = selected;
        this.avatarSaved = false;
        this.uploaded = '';
        this.error = '';
      }
    } catch (_) {
      this.error = '无法读取所选图片，请重新选择';
    }
  }

  private selectBirthday(): void {
    this.picker = '';
    this.getUIContext().showDatePickerDialog({
      start: new Date(1900, 0, 1), end: new Date(),
      selected: this.birthday ? new Date(this.birthday * 1000) : new Date(2000, 0, 1),
      onDateAccept: (date: Date) => {
        this.birthday = Math.floor(new Date(date.getFullYear(), date.getMonth(), date.getDate()).getTime() / 1000);
      }
    });
  }

  @Computed
  get birthLabel(): string {
    const date = new Date(this.birthday * 1000);
    return this.birthday ? `${date.getFullYear()}年${date.getMonth() + 1}月${date.getDate()}日` : '未设置';
  }

  @Computed
  get regionLabel(): string {
    const region = this.location;
    return [region.province, region.city === region.province ? '' : region.city, region.district]
      .filter((name: string) => !!name).join(' · ') || '未设置';
  }

  private async save(): Promise<void> {
    const original = this.original;
    const name = this.nickname.trim();
    if (!original || !name || this.saving) {
      return;
    }
    this.saving = true;
    this.onSaving(true);
    this.error = '';
    const api = this.session.api;
    const place = this.location;
    let field = '头像';
    try {
      if (this.picture && !this.avatarSaved && !this.uploaded) {
        const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
        await withAttachment(this.picture, context.cacheDir, async (source: UploadSource): Promise<void> => {
          this.uploaded = (await api.media.upload.execute(source)).imageUrl;
        });
      }
      if (!this.active || !this.session.isActive()) {
        return;
      }
      if (this.uploaded) {
        await api.user.editAvatar.execute({ avatarUrl: this.uploaded });
        this.avatarSaved = true;
        this.uploaded = '';
      }
      field = '昵称';
      if (name !== this.savedName && this.active && this.session.isActive()) {
        await api.user.editNickname.execute({ nickname: name });
        this.savedName = name;
      }
      if (!this.active || !this.session.isActive()) {
        return;
      }
      field = '个人资料';
      if (this.introduction !== (original.introduction ?? '') || this.gender !== (original.gender ?? 0) ||
        this.birthday !== (original.birthday ?? 0) || place.locationCode !== (original.locationCode ?? '') ||
        place.province !== (original.province ?? '') || place.city !== (original.city ?? '') ||
        place.district !== (original.district ?? '')) {
        const data: UserSaveUserDataRequest = { introduction: this.introduction, gender: this.gender,
          birthday: this.birthday, province: place.province, city: place.city, district: place.district,
          locationCode: place.locationCode };
        await api.user.saveUserData.execute(data);
      }
      if (this.active && this.session.isActive()) {
        this.onSaved();
      }
    } catch (error) {
      this.error = field + '保存失败：' + actionError(this.session, error as Error, this.onExpired);
    } finally {
      this.saving = false;
      this.onSaving(false);
    }
  }

  @Builder
  choice(label: string, value: string, open: () => void) {
    Row({ space: 12 }) {
      Text(label).fontSize(Motion.body)
      Text(value).fontSize(14).opacity(0.7).layoutWeight(1).textAlign(TextAlign.End)
      SymbolGlyph($r('sys.symbol.chevron_right')).fontSize(14).opacity(0.5)
    }.width('100%').constraintSize({ minHeight: 52 }).accessibilityGroup(true)
    .accessibilityRole(AccessibilityRoleType.BUTTON).onClick(open)
  }

  build() {
    Column({ space: 14 }) {
      if (this.loading) {
        LoadingProgress().width(32).height(32).accessibilityText('正在读取个人资料')
      } else if (this.original) {
        Column({ space: 6 }) {
          if (this.picture) {
            Image(this.picture.uri).width(76).height(76).borderRadius(38).objectFit(ImageFit.Cover)
          } else {
            Avatar({ name: this.nickname, url: this.user.avatarUrl, avatarSize: 76 })
          }
          Text('更换头像').fontSize(14).fontColor($r('sys.color.ohos_id_color_activated'))
        }.accessibilityGroup(true).accessibilityRole(AccessibilityRoleType.BUTTON)
        .onClick(() => { this.chooseAvatar(); })
        Column({ space: 10 }) {
          Text('昵称').fontSize(Motion.body)
          TextInput({ text: this.nickname, placeholder: '输入昵称' }).onChange((value: string) => { this.nickname = value; })
          Text('个人简介').fontSize(Motion.body)
          TextArea({ text: this.introduction, placeholder: '介绍一下自己' }).height(96)
            .onChange((value: string) => { this.introduction = value; })
        }.width('100%').alignItems(HorizontalAlign.Start).padding(16)
        .backgroundColor($r('app.color.profile_card')).borderRadius(Motion.card)
        Column() {
          this.choice('性别', GENDERS[this.gender - 1] || '未设置', () => {
            this.genderIndex = GENDERS[this.gender - 1] ? this.gender - 1 : 0;
            this.picker = this.picker === 'gender' ? '' : 'gender';
          })
          if (this.picker === 'gender') {
            UIPickerComponent({ selectedIndex: this.genderIndex }) {
              ForEach(GENDERS, (label: string) => { Text(label) }, (label: string) => label)
            }.width('100%').height(144).displayedItemCount(3).canLoop(false)
            .onChange((index: number) => { this.genderIndex = index; })
            Row() {
              Button('取消').buttonStyle(ButtonStyleMode.TEXTUAL).onClick(() => { this.picker = ''; })
              Blank()
              Button('确定').buttonStyle(ButtonStyleMode.TEXTUAL).onClick(() => {
                this.gender = this.genderIndex + 1;
                this.picker = '';
              })
            }.width('100%')
          }
          Divider().opacity(0.5)
          this.choice('生日', this.birthLabel, () => { this.selectBirthday(); })
          Divider().opacity(0.5)
          this.choice('所在地', this.regionLabel, () => { this.picker = this.picker === 'region' ? '' : 'region'; })
          if (this.picker === 'region') {
            RegionPicker({ location: this.location, onAccept: (place: ProfileLocation) => {
              this.location = place;
              this.picker = '';
            }, onCancel: () => { this.picker = ''; } })
          }
        }.width('100%').padding({ left: 16, right: 16 })
        .backgroundColor($r('app.color.profile_card')).borderRadius(Motion.card)
      }
      if (this.error) {
        Text(this.error).fontSize(14).fontColor($r('sys.color.ohos_id_color_warning'))
      }
      if (!this.loading && !this.original) {
        Button('重新加载').onClick(() => { this.load(); })
      } else if (!this.loading) {
        Button(this.saving ? '正在保存…' : '保存').width('100%')
          .enabled(!!this.nickname.trim() && !this.picker).onClick(() => { this.save(); })
      }
    }.width('100%').enabled(!this.saving)
  }
}
