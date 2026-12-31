import { UIContext } from '@kit.ArkUI';
import { util } from '@kit.ArkTS';
import { preferences } from '@kit.ArkData';

export async function deviceId(ui: UIContext): Promise<string> {
  const fallback = util.generateRandomUUID();
  try {
    const context = ui.getHostContext();
    if (context) {
      const store = preferences.getPreferencesSync(context, { name: 'installation' });
      const existing = store.getSync('deviceId', '');
      if (typeof existing === 'string' && existing.length > 0) {
        return existing;
      }
      store.putSync('deviceId', fallback);
      await store.flush();
    }
  } catch (error) {
    console.warn('ArkMehat: installation preferences unavailable');
  }
  return fallback;
}
