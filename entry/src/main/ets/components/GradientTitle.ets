import { BlurStrategy, HdsNavigationTitleBarOptions, HdsNavigationMenuItemOptions,
  ScrollEffectType, hdsMaterial } from '@kit.UIDesignKit';

export function titleAction(label: string, icon: Resource, action: () => void,
  enabled: boolean = true): HdsNavigationMenuItemOptions {
  return { content: { label: label, icon: icon, action: action, isEnabled: enabled } };
}

export function gradientTitle(name: string, items: HdsNavigationMenuItemOptions[] = [],
  maxCount: number = 3, immersive: boolean = false): HdsNavigationTitleBarOptions {
  return {
    avoidLayoutSafeArea: immersive,
    enableComponentSafeArea: !immersive,
    content: {
      title: { mainTitle: name },
      menu: items.length ? { value: items, maxCount: maxCount } : undefined
    },
    style: {
      blurStrategy: BlurStrategy.ENABLE,
      systemMaterialEffect: {
        materialType: hdsMaterial.MaterialType.ADAPTIVE,
        materialLevel: hdsMaterial.MaterialLevel.ADAPTIVE
      },
      scrollEffectOpts: { enableScrollEffect: true, scrollEffectType: ScrollEffectType.GRADIENT_BLUR }
    }
  };
}
