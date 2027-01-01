import { BlurStrategy, HdsNavigationTitleBarOptions, HdsNavigationMenuItemOptions,
  ScrollEffectType, hdsMaterial } from '@kit.UIDesignKit';

// FREE expands at scroll origin. A pull starting on the mini title misses the list below it.
export function pullTitle(event: GestureEvent, inset: number, paths: NavPathStack, scroller: Scroller): void {
  const finger = event.fingerList?.[0];
  if (!finger || paths.size() !== 0 || event.offsetY <= Math.abs(event.offsetX)) {
    return;
  }
  const start = finger.localY - event.offsetY - inset;
  if (start >= 0 && start <= 56 && scroller.currentOffset()?.yOffset > 0) {
    scroller.scrollTo({ xOffset: 0, yOffset: 0, animation: { duration: 280, curve: Curve.EaseOut } });
  }
}

export function titleAction(label: string, icon: Resource, action: () => void,
  enabled: boolean = true): HdsNavigationMenuItemOptions {
  return { content: { label: label, icon: icon, action: action, isEnabled: enabled } };
}

export function gradientTitle(name: string, items: HdsNavigationMenuItemOptions[] = [],
  maxCount: number = 3, immersive: boolean = false): HdsNavigationTitleBarOptions {
  return {
    avoidLayoutSafeArea: true,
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
