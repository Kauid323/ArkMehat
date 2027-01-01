import { AbilityConstant, Configuration, ConfigurationConstant, UIAbility } from '@kit.AbilityKit';
import type { Want } from '@kit.AbilityKit';
import { deviceInfo } from '@kit.BasicServicesKit';
import type { BusinessError } from '@kit.BasicServicesKit';
import { pushService } from '@kit.PushKit';
import { window } from '@kit.ArkUI';
import { notifications } from '../notification/NotificationService';
import { fileTransfer } from '../store/FileTransfer';

export default class EntryAbility extends UIAbility {
  private mainWindow: window.Window | undefined = undefined;

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    fileTransfer.init(this.context.filesDir);
    notifications.initialize(this.context);
    notifications.handleWant(want);
    this.setupPush();
  }

  onNewWant(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    notifications.handleWant(want);
  }

  onForeground(): void {
    notifications.setForeground(true);
  }

  onBackground(): void {
    notifications.setForeground(false);
  }

  private setupPush(): void {
    try {
      pushService.getToken().then((token: string) => {
        if (token) {
          notifications.setPushToken(token);
        }
      }).catch((_error: BusinessError) => {
        // Push Kit needs AGC configuration; local notifications still work without it.
      });
      pushService.on('tokenUpdate', this, (token: string) => {
        if (token) {
          notifications.setPushToken(token);
        }
      });
    } catch (_error) {
      console.warn('ArkMehat: push service unavailable');
    }
  }

  private async updateBars(config: Configuration): Promise<void> {
    if (deviceInfo.deviceType === 'phone' || deviceInfo.deviceType === 'tablet') {
      const dark = config.colorMode === ConfigurationConstant.ColorMode.COLOR_MODE_DARK;
      const foreground = dark ? '#FFFFFF' : '#191919';
      try {
        await this.mainWindow?.setWindowSystemBarProperties({
          statusBarColor: '#00000000',
          navigationBarColor: '#00000000',
          statusBarContentColor: foreground,
          navigationBarContentColor: foreground
        });
      } catch (error) {
        console.warn('ArkMehat: system bars unavailable');
      }
    }
  }

  private async load(stage: window.WindowStage): Promise<void> {
    try {
      this.mainWindow = stage.getMainWindowSync();
      if (deviceInfo.deviceType !== '2in1') {
        await this.mainWindow.setWindowLayoutFullScreen(true);
      }
      await this.updateBars(this.context.config);
    } catch (error) {
      console.warn('ArkMehat: using default window layout');
    }
    try {
      await stage.loadContent('pages/Index');
    } catch (error) {
      console.error('ArkMehat: failed to load the main page');
    }
  }

  onWindowStageCreate(stage: window.WindowStage): void {
    this.load(stage);
  }

  onConfigurationUpdate(config: Configuration): void {
    this.updateBars(config);
  }

  onWindowStageDestroy(): void {
    this.mainWindow = undefined;
  }
}
