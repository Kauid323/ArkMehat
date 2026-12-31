import { UIAbility } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';

export default class EntryAbility extends UIAbility {
  onWindowStageCreate(stage: window.WindowStage): void {
    try {
      stage.loadContent('pages/Index').catch(() => {
        console.error('ArkMehat: failed to load the main page');
      });
    } catch (error) {
      console.error('ArkMehat: invalid window stage');
    }
  }
}
