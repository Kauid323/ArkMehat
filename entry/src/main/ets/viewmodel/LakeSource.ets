import type { LakesideListResultListItem } from 'yhclient';

export const LAKE_TITLES: string[] = ['推荐', '群聊', '文章', '产品'];

@ObservedV2
export class LakeSection {
  readonly tab: number;
  @Trace items: LakesideListResultListItem[] = [];
  @Trace loading: boolean = false;
  @Trace error: string = '';

  constructor(tab: number) {
    this.tab = tab;
  }
}

export class LakeSource implements IDataSource {
  private items: LakesideListResultListItem[] = [];
  private ids: Set<string> = new Set<string>();
  private listeners: Set<DataChangeListener> = new Set<DataChangeListener>();
  private revision: number = 0;

  totalCount(): number {
    return this.items.length;
  }

  getData(index: number): LakesideListResultListItem {
    return this.items[index];
  }

  key(item: LakesideListResultListItem, index: number): string {
    return this.revision + ':' + (item.id ? 'id:' + item.id : 'row:' + index);
  }

  registerDataChangeListener(listener: DataChangeListener): void {
    this.listeners.add(listener);
  }

  unregisterDataChangeListener(listener: DataChangeListener): void {
    this.listeners.delete(listener);
  }

  update(page: LakesideListResultListItem[], append: boolean): number {
    if (!append) {
      this.items = [];
      this.ids.clear();
      this.revision++;
    }
    const start = this.items.length;
    for (const item of page) {
      if (item.id) {
        if (this.ids.has(item.id)) {
          continue;
        }
        this.ids.add(item.id);
      }
      const index = this.items.length;
      this.items.push(item);
      if (append) {
        this.listeners.forEach(listener => listener.onDataAdd(index));
      }
    }
    if (!append) {
      this.listeners.forEach(listener => listener.onDataReloaded());
    }
    return this.items.length - start;
  }
}
