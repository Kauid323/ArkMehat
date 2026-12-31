import { util } from '@kit.ArkTS';
import { preferences } from '@kit.ArkData';
import { ApiError, SessionFactory } from 'yhclient';
import type { SessionScope } from 'yhclient';

@ComponentV2
export struct LoginPage {
  @Param initialMessage: string = '';
  @Event onLogin: (session: SessionScope) => void = () => {};
  @Local email: string = '';
  @Local password: string = '';
  @Local tokenMode: boolean = false;
  @Local loading: boolean = false;
  @Local message: string = '';
  private factory: SessionFactory = new SessionFactory();
  private generation: number = 0;
  private installationId: string = '';

  aboutToAppear(): void {
    this.message = this.initialMessage;
  }

  aboutToDisappear(): void {
    this.generation++;
    this.password = '';
  }

  private async deviceId(): Promise<string> {
    if (this.installationId.length > 0) {
      return this.installationId;
    }
    const fallback = util.generateRandomUUID();
    try {
      const context = this.getUIContext().getHostContext();
      if (context) {
        const store = preferences.getPreferencesSync(context, { name: 'installation' });
        const existing = store.getSync('deviceId', '');
        if (typeof existing === 'string' && existing.length > 0) {
          this.installationId = existing;
          return existing;
        }
        store.putSync('deviceId', fallback);
        await store.flush();
      }
    } catch (error) {
      console.warn('ArkMehat: installation preferences unavailable');
    }
    this.installationId = fallback;
    return fallback;
  }

  private async connect(): Promise<void> {
    if (this.loading) {
      return;
    }
    const generation = ++this.generation;
    this.message = '';
    this.loading = true;
    try {
      const id = this.tokenMode ? '' : await this.deviceId();
      if (generation !== this.generation) {
        return;
      }
      const session = this.tokenMode ? await this.factory.loginWithToken(this.password, true) :
        await this.factory.loginWithEmail(this.email, this.password, id, true);
      if (generation !== this.generation) {
        session.dispose();
        return;
      }
      this.password = '';
      if (!this.factory.remembered) {
        this.getUIContext().getPromptAction().showToast({ message: '安全存储不可用，本次登录仅在运行期间有效' });
      }
      this.onLogin(session);
    } catch (error) {
      if (generation === this.generation) {
        this.password = '';
        this.message = error instanceof ApiError ? error.message : '登录失败，请稍后重试';
        this.loading = false;
      }
    }
  }

  build() {
    Navigation() {
      Scroll() {
        Column({ space: 12 }) {
          Row({ space: 10 }) {
            Image($r('app.media.app_icon')).width(40).height(40).borderRadius(10)
            Column({ space: 2 }) {
              Text('ArkMehat').fontSize(18).fontWeight(FontWeight.Medium)
              Text(this.tokenMode ? '云湖令牌登录' : '云湖账号登录').fontSize(13).opacity(0.65)
            }.alignItems(HorizontalAlign.Start)
          }.width('100%').margin({ bottom: 8 })
          if (!this.tokenMode) {
            TextInput({ placeholder: '邮箱地址', text: this.email })
              .type(InputType.Email).enabled(!this.loading).height(44).fontSize(15).borderRadius(10)
              .onChange((value: string) => { this.email = value; })
          }
          TextInput({ placeholder: this.tokenMode ? '云湖 API Token' : '密码', text: this.password })
            .type(InputType.Password).enabled(!this.loading).height(44).fontSize(15).borderRadius(10)
            .onChange((value: string) => { this.password = value; })
          if (this.message.length > 0) {
            Text(this.message).fontColor($r('sys.color.ohos_id_color_warning')).fontSize(13).width('100%')
          }
          Button(this.loading ? '正在登录…' : '登录').width('100%').height(42).fontSize(15)
            .enabled(!this.loading && this.password.length > 0 && (this.tokenMode || this.email.trim().length > 0))
            .onClick(() => { this.connect(); })
          Button(this.tokenMode ? '改用邮箱登录' : '使用令牌登录').buttonStyle(ButtonStyleMode.TEXTUAL).fontSize(14)
            .enabled(!this.loading).onClick(() => {
              this.tokenMode = !this.tokenMode;
              this.password = '';
              this.message = '';
            })
        }.width('100%').constraintSize({ maxWidth: 360 }).padding({ top: 20, bottom: 20 })
      }.width('100%').height('100%').padding({ left: 24, right: 24 })
    }
    .mode(NavigationMode.Stack)
    .title('登录', { backgroundColor: $r('app.color.start_window_background') })
    .titleMode(NavigationTitleMode.Free)
    .backgroundColor($r('app.color.start_window_background'))
  }
}
