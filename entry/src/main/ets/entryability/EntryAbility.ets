import { Configuration, ConfigurationConstant, UIAbility } from '@kit.AbilityKit';
import { deviceInfo } from '@kit.BasicServicesKit';
import { window } from '@kit.ArkUI';

export default class EntryAbility extends UIAbility {
  private mainWindow: window.Window | undefined = undefined;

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
        // Keep layout inside the system insets. Only the root background paints beyond them.
        await this.mainWindow.setWindowLayoutFullScreen(false);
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
