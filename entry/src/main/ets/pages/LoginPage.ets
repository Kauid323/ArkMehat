import { HdsNavigation, HdsNavigationTitleMode } from '@kit.UIDesignKit';
import { gradientTitle } from '../components/GradientTitle';
import { common } from '@kit.AbilityKit';
import { Motion } from '../components/Motion';
import { deviceId } from '../store/Installation';
import { ApiError, SessionFactory } from 'yhclient';
import type { PublicApi, SessionScope, VerificationGetVerificationCodeRequest } from 'yhclient';

@ComponentV2
export struct LoginPage {
  @Param initialMessage: string = '';
  @Event onLogin: (session: SessionScope) => void = () => {};
  @Local entered: boolean = false;
  @Local email: string = '';
  @Local password: string = '';
  @Local loading: boolean = false;
  @Local message: string = '';
  private factory: SessionFactory = new SessionFactory();
  private generation: number = 0;

  @Local mode: string = 'phone';
  @Local mobile: string = '';
  @Local challenge: string = '';
  @Local pictureCode: string = '';
  @Local sms: string = '';
  @Local pending: boolean = false;
  @Local remaining: number = 0;
  @Local agreed: boolean = false;
  private challengeId: string = '';
  private challengeMobile: string = '';
  @Local tile: string = '';
  @Local tileX: number = 0;
  @Local tileY: number = 0;
  @Local tileWidth: number = 0;
  @Local tileHeight: number = 0;
  @Local masterWidth: number = 1;
  @Local masterHeight: number = 1;
  @Local cooldownMobile: string = '';
  private timer: number = -1;

  @Computed
  get cooling(): boolean {
    return this.remaining > 0 && this.mobile === this.cooldownMobile;
  }
  private api: PublicApi = this.factory.publicApi();

  private switchMode(mode: string): void {
    if (this.loading || this.pending || this.mode === mode) {
      return;
    }
    this.password = '';
    this.sms = '';
    this.message = '';
    this.resetPicture();
    Motion.change(this.getUIContext(), () => { this.mode = mode; });
  }

  private resetPicture(): void {
    this.challengeId = '';
    this.challengeMobile = '';
    this.tile = '';
    this.tileX = 0;
    this.pictureCode = '';
    this.challenge = '';
  }

  private countdown(): void {
    this.cooldownMobile = this.mobile;
    clearInterval(this.timer);
    const until = Date.now() + 60000;
    this.remaining = 60;
    this.timer = setInterval(() => {
      this.remaining = Math.max(0, Math.ceil((until - Date.now()) / 1000));
      if (!this.remaining) {
        clearInterval(this.timer);
      }
    }, 1000);
  }

  private imageSource(value: string): string {
    const base64 = value.trim().replace(/^image\/+png;base64,?/i, '');
    return base64.startsWith('data:image/') ? base64 : 'data:image/png;base64,' + base64;
  }

  private async requestChallenge(slide: boolean): Promise<void> {
    if (this.pending || this.loading || this.cooling) {
      return;
    }
    if (!/^1[0-9]{10}$/.test(this.mobile)) {
      this.message = '请输入 11 位手机号';
      return;
    }
    const generation = this.generation;
    this.resetPicture();
    this.pending = true;
    this.message = '';
    try {
      if (slide) {
        const result = await this.api.captchaGet.execute();
        if (generation !== this.generation) {
          return;
        }
        const width = result.master_size?.width ?? 0;
        const height = result.master_size?.height ?? 0;
        const w = result.tile_size?.width ?? 0;
        const h = result.tile_size?.height ?? 0;
        const y = result.tile_y ?? -1;
        if (!result.id || !result.master_image || !result.tile_image || width <= w || w <= 0 || h <= 0 ||
          y < 0 || y + h > height) {
          this.message = '滑块加载失败，请刷新或使用图形验证码';
          return;
        }
        this.masterWidth = width;
        this.masterHeight = height;
        this.tileWidth = w;
        this.tileHeight = h;
        this.tileY = y;
        this.tile = this.imageSource(result.tile_image);
        this.challengeId = result.id;
        this.challenge = this.imageSource(result.master_image);
      } else {
        const result = await this.api.userCaptcha.execute();
        if (generation !== this.generation) {
          return;
        }
        if (!result.id || !result.b64s) {
          this.message = '图形验证码加载失败，请刷新或使用滑块';
          return;
        }
        this.challengeId = result.id;
        this.challenge = this.imageSource(result.b64s);
      }
      this.challengeMobile = this.mobile;
    } catch (error) {
      if (generation === this.generation) {
        this.message = error instanceof ApiError ? error.message : '获取人机验证失败，请重试';
      }
    } finally {
      if (generation === this.generation) {
        this.pending = false;
      }
    }
  }

  private async sendSms(): Promise<void> {
    if (this.pending || this.loading || this.cooling || !this.challengeId || this.mobile !== this.challengeMobile ||
      (this.tile ? this.tileX <= 0 : !this.pictureCode.trim())) {
      return;
    }
    const generation = this.generation;
    this.pending = true;
    this.message = '';
    try {
      const request: VerificationGetVerificationCodeRequest = { mobile: this.mobile, id: this.challengeId,
        code: this.pictureCode.trim(), platform: 'harmonyos' };
      if (this.tile) {
        request.captcha_type = 'slide';
        request.x = Math.round(this.tileX);
      }
      await this.api.verificationGetVerificationCode.execute(request);
      if (generation === this.generation) {
        this.sms = '';
        this.countdown();
        this.getUIContext().getPromptAction().showToast({ message: '短信验证码已发送' });
      }
    } catch (error) {
      if (generation === this.generation) {
        this.message = error instanceof ApiError ? error.message : '发送失败，请重新验证';
      }
    } finally {
      if (generation === this.generation) {
        this.resetPicture();
        this.pending = false;
      }
    }
  }

  private imageFailed(): void {
    this.resetPicture();
    this.message = '验证码图片无法显示，请重新获取';
  }

  @Builder
  puzzle() {
    Stack({ alignContent: Alignment.TopStart }) {
      Image(this.challenge).width('100%').height('100%').objectFit(ImageFit.Fill).draggable(false)
        .onError(() => { this.imageFailed(); })
      Image(this.tile).objectFit(ImageFit.Fill).draggable(false)
        .width(this.tileWidth * 100 / this.masterWidth + '%').height(this.tileHeight * 100 / this.masterHeight + '%')
        .position({ x: this.tileX * 100 / this.masterWidth + '%', y: this.tileY * 100 / this.masterHeight + '%' })
        .onError(() => { this.imageFailed(); })
    }.width('100%').aspectRatio(this.masterWidth / this.masterHeight).borderRadius(Motion.field).clip(true)
    Text('拖动滑块，让拼图与缺口重合').fontSize(Motion.caption)
    Slider({ value: this.tileX, min: 0, max: this.masterWidth - this.tileWidth, step: 1 })
      .accessibilityText('拖动拼图').enabled(!this.pending).onChange((value: number) => { this.tileX = value; })
  }

  private async agreement(path: string): Promise<void> {
    try {
      const context = this.getUIContext().getHostContext() as common.UIAbilityContext;
      await context.openLink('https://www.yhchat.com/support/' + path);
    } catch (error) {
      this.message = '无法打开链接，请访问 www.yhchat.com/support/' + path;
    }
  }

  @Builder
  phoneForm() {
    TextInput({ placeholder: '手机号', text: this.mobile }).type(InputType.PhoneNumber)
      .constraintSize({ minHeight: 48 }).borderRadius(Motion.field).enabled(!this.pending && !this.loading)
      .onChange((value: string) => {
        this.mobile = value.replace(/\s/g, '');
        this.sms = '';
        this.message = '';
        this.resetPicture();
      })
    if (!this.cooling) {
      Row({ space: 8 }) {
        Button(this.challenge && !this.tile ? '刷新图形码' : '图形验证').layoutWeight(1)
          .buttonStyle(ButtonStyleMode.NORMAL).onClick(() => { this.requestChallenge(false); })
        Button(this.tile ? '刷新滑块' : '滑块验证').layoutWeight(1)
          .buttonStyle(ButtonStyleMode.NORMAL).onClick(() => { this.requestChallenge(true); })
      }.width('100%').enabled(!this.pending && !this.loading)
    }
    if (this.tile) {
      this.puzzle()
    } else if (this.challenge) {
      Row({ space: 8 }) {
        TextInput({ placeholder: '图形验证码', text: this.pictureCode }).layoutWeight(1)
          .constraintSize({ minHeight: 48 }).enabled(!this.pending)
          .onChange((value: string) => { this.pictureCode = value; })
        Image(this.challenge).width(120).height(48).objectFit(ImageFit.Contain).backgroundColor(Color.White)
          .accessibilityText('点击更换图形验证码').onClick(() => { this.requestChallenge(false); })
          .onError(() => { this.imageFailed(); })
      }.width('100%').transition(Motion.reveal())
    }
    Row({ space: 8 }) {
      TextInput({ placeholder: '短信验证码', text: this.sms }).layoutWeight(1).type(InputType.Number)
        .constraintSize({ minHeight: 48 }).enabled(!this.loading && !this.pending)
        .onChange((value: string) => { this.sms = value; })
      Button(this.pending ? '请稍候…' : this.cooling ? this.remaining + ' 秒后重发' :
        '发送短信').fontSize(14).constraintSize({ minHeight: 44 })
        .enabled(!this.pending && !this.loading && !this.cooling && !!this.challenge &&
          (this.tile ? this.tileX > 0 : !!this.pictureCode.trim()))
        .onClick(() => { this.sendSms(); })
    }.width('100%')
    Row() {
      Checkbox().select(this.agreed).accessibilityText('已阅读并同意云湖用户协议和隐私协议')
        .onChange((value: boolean) => { this.agreed = value; })
      Text('同意云湖').fontSize(Motion.caption)
      Button('用户协议').buttonStyle(ButtonStyleMode.TEXTUAL).fontSize(Motion.caption).padding(6)
        .onClick(() => { this.agreement('agreement'); })
      Button('隐私协议').buttonStyle(ButtonStyleMode.TEXTUAL).fontSize(Motion.caption).padding(6)
        .onClick(() => { this.agreement('privacy_policy'); })
    }.width('100%').enabled(!this.loading)
  }

  aboutToAppear(): void {
    this.message = this.initialMessage;
  }

  aboutToDisappear(): void {
    this.generation++;
    clearInterval(this.timer);
    this.api.dispose();
    this.resetPicture();
    this.sms = '';
    this.password = '';
  }

  private async connect(): Promise<void> {
    if (this.loading || this.pending) {
      return;
    }
    const generation = ++this.generation;
    this.message = '';
    Motion.change(this.getUIContext(), () => { this.loading = true; });
    try {
      const id = this.mode === 'token' ? '' : await deviceId(this.getUIContext());
      if (generation !== this.generation) {
        return;
      }
      const session = this.mode === 'phone' ? await this.factory.loginWithVerification(this.mobile, this.sms, id, true) :
        this.mode === 'token' ? await this.factory.loginWithToken(this.password, true) :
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
        this.sms = '';
        const reason = error instanceof ApiError ? error.message : '登录失败，请稍后重试';
        Motion.change(this.getUIContext(), () => {
          this.message = reason;
          this.loading = false;
        });
      }
    }
  }

  private scroller: Scroller = new Scroller();

  build() {
    HdsNavigation() {
      Scroll(this.scroller) {
        Column({ space: 12 }) {
          Row({ space: 10 }) {
            Image($r('app.media.app_icon')).width(52).height(52).borderRadius(Motion.field)
              .scale({ x: this.entered ? 1 : 0.78, y: this.entered ? 1 : 0.78 })
              .opacity(this.entered ? 1 : 0.25)
              .onAppear(() => { Motion.expand(this.getUIContext(), () => { this.entered = true; }); })
            Column({ space: 2 }) {
              Text('ArkMehat').fontSize(Motion.heading).fontWeight(FontWeight.Medium)
              Text(this.mode === 'phone' ? '手机号登录 / 注册' : this.mode === 'email' ? '邮箱登录' : '令牌登录').fontSize(Motion.caption).opacity(0.65)
            }.alignItems(HorizontalAlign.Start)
          }.width('100%').margin({ bottom: 8 })
          if (this.mode === 'phone') {
            this.phoneForm()
          } else if (this.mode === 'email') {
            TextInput({ placeholder: '邮箱地址', text: this.email })
              .type(InputType.Email).enabled(!this.loading).constraintSize({ minHeight: 48 }).fontSize(Motion.body).borderRadius(Motion.field)
              .onChange((value: string) => { this.email = value; })
          }
          if (this.mode !== 'phone') {
            TextInput({ placeholder: this.mode === 'token' ? '云湖 API Token' : '密码', text: this.password })
              .type(InputType.Password).enabled(!this.loading).constraintSize({ minHeight: 48 }).fontSize(Motion.body).borderRadius(Motion.field)
              .onChange((value: string) => { this.password = value; })
          }
          if (this.message.length > 0) {
            Text(this.message).fontColor($r('sys.color.ohos_id_color_warning')).fontSize(Motion.caption).width('100%').transition(Motion.reveal())
          }
          Button() {
            Row({ space: 8 }) {
              if (this.loading) {
                LoadingProgress().width(20).height(20).color(Color.White).transition(Motion.reveal())
              }
              Text(this.loading ? '正在登录…' : this.mode === 'phone' ? '登录 / 注册' : '登录').fontSize(Motion.body).fontColor(Color.White)
            }
          }.width('100%').constraintSize({ minHeight: 48 }).backgroundColor($r('app.color.accent_solid'))
            .enabled(!this.loading && !this.pending && (this.mode === 'phone' ?
              this.agreed && /^1[0-9]{10}$/.test(this.mobile) && !!this.sms.trim() :
              !!this.password && (this.mode === 'token' || !!this.email.trim())))
            .onClick(() => { this.connect(); })
          Flex({ wrap: FlexWrap.Wrap, justifyContent: FlexAlign.Center }) {
            if (this.mode !== 'phone') {
              Button('手机号登录 / 注册').buttonStyle(ButtonStyleMode.TEXTUAL).fontSize(14)
                .onClick(() => { this.switchMode('phone'); })
            }
            if (this.mode !== 'email') {
              Button('邮箱登录').buttonStyle(ButtonStyleMode.TEXTUAL).fontSize(14)
                .onClick(() => { this.switchMode('email'); })
            }
            if (this.mode !== 'token') {
              Button('令牌登录').buttonStyle(ButtonStyleMode.TEXTUAL).fontSize(14)
                .onClick(() => { this.switchMode('token'); })
            }
          }.enabled(!this.loading && !this.pending)
        }.width('100%').constraintSize({ maxWidth: 360 }).padding({ top: 20, bottom: 20 })
      }.width('100%').height('100%').padding({ left: 24, right: 24 })
    }
    .mode(NavigationMode.Stack)
    .titleBar(gradientTitle('登录'))
    .bindToScrollable([this.scroller])
    .titleMode(HdsNavigationTitleMode.FREE)
    .backgroundColor($r('app.color.start_window_background'))
  }
}
