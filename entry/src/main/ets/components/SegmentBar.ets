import { SegmentButton, SegmentButtonOptions, ItemRestriction, SegmentButtonTextItem } from '@kit.ArkUI';

// SegmentButton uses V1 @ObjectLink and @Link. Keep the binding inside this adapter.
@Component
export struct SegmentBar {
  labels: string[] = [];
  @Prop @Watch('syncSelection') selected: number = 0;
  onSelect: (index: number) => void = () => {};
  @State private options?: SegmentButtonOptions = undefined;
  @State @Watch('selectionChanged') private indexes: number[] = [];

  aboutToAppear(): void {
    const items = this.labels.map((label: string): SegmentButtonTextItem => ({ text: label }));
    this.options = SegmentButtonOptions.tab({ buttons: items as ItemRestriction<SegmentButtonTextItem> });
    this.syncSelection();
  }

  private syncSelection(): void {
    if (this.indexes[0] !== this.selected) {
      this.indexes = [this.selected];
    }
  }

  private selectionChanged(): void {
    if (this.indexes.length && this.indexes[0] !== this.selected) {
      this.onSelect(this.indexes[0]);
    }
  }

  build() {
    if (this.options) {
      SegmentButton({ options: this.options, selectedIndexes: $indexes }).width('100%')
    }
  }
}
