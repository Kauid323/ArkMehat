import { util } from '@kit.ArkTS';

interface Region {
  code: string;
  name: string;
  children: Region[];
}

export interface ProfileLocation {
  province: string;
  city: string;
  district: string;
  locationCode: string;
}

@ComponentV2
export struct RegionPicker {
  @Require @Param location: ProfileLocation;
  @Event onAccept: (value: ProfileLocation) => void = () => {};
  @Event onCancel: () => void = () => {};
  @Local provinces: Region[] = [];
  @Local province: number = 0;
  @Local city: number = 0;
  @Local district: number = 0;
  @Local failed: boolean = false;

  aboutToAppear(): void {
    this.load();
  }

  private async load(): Promise<void> {
    try {
      const context = this.getUIContext().getHostContext();
      if (!context) {
        this.failed = true;
        return;
      }
      // Bundled from @vant/area-data 2.2.0 (see LICENSES/vant-area-data-MIT.txt).
      const bytes = await context.resourceManager.getRawFileContent('regions.json');
      const regions = JSON.parse(util.TextDecoder.create('utf-8').decodeToString(bytes)) as Region[];
      const code = this.location.locationCode;
      this.province = Math.max(0, regions.findIndex((item: Region) => code ?
        item.code.slice(0, 2) === code.slice(0, 2) : item.name === this.location.province));
      const cities = regions[this.province].children;
      this.city = Math.max(0, cities.findIndex((item: Region) => code ?
        item.code.slice(0, 4) === code.slice(0, 4) : item.name === this.location.city));
      this.district = Math.max(0, cities[this.city].children.findIndex((item: Region) => code ?
        item.code === code : item.name === this.location.district));
      this.provinces = regions;
    } catch (_) {
      this.failed = true;
    }
  }

  @Computed
  get cities(): Region[] {
    return this.provinces[this.province]?.children ?? [];
  }

  @Computed
  get districts(): Region[] {
    return this.cities[this.city]?.children ?? [];
  }

  private accept(): void {
    const district = this.districts[this.district];
    if (district) {
      this.onAccept({ province: this.provinces[this.province].name, city: this.cities[this.city].name,
        district: district.name, locationCode: district.code });
    }
  }

  build() {
    Column({ space: 8 }) {
      if (this.provinces.length) {
        Row() {
          UIPickerComponent({ selectedIndex: this.province }) {
            ForEach(this.provinces, (item: Region) => {
              Text(item.name).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
            }, (item: Region) => item.code)
          }.layoutWeight(1).height(160).displayedItemCount(5).canLoop(false).accessibilityText('省份')
          .onChange((index: number) => {
            if (index !== this.province && this.provinces[index]) {
              this.province = index;
              this.city = 0;
              this.district = 0;
            }
          })
          UIPickerComponent({ selectedIndex: this.city }) {
            ForEach(this.cities, (item: Region) => {
              Text(item.name).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
            }, (item: Region) => item.code)
          }.layoutWeight(1).height(160).displayedItemCount(5).canLoop(false).accessibilityText('城市')
          .onChange((index: number) => {
            if (index !== this.city && this.cities[index]) {
              this.city = index;
              this.district = 0;
            }
          })
          UIPickerComponent({ selectedIndex: this.district }) {
            ForEach(this.districts, (item: Region) => {
              Text(item.name).maxLines(1).textOverflow({ overflow: TextOverflow.Ellipsis })
            }, (item: Region) => item.code)
          }.layoutWeight(1).height(160).displayedItemCount(5).canLoop(false).accessibilityText('区县')
          .onChange((index: number) => {
            if (this.districts[index]) {
              this.district = index;
            }
          })
        }.width('100%')
      } else if (this.failed) {
        Text('地区数据加载失败，请重新选择')
      } else {
        LoadingProgress().width(24).height(24)
      }
      Row() {
        Button('取消').buttonStyle(ButtonStyleMode.TEXTUAL).onClick(() => { this.onCancel(); })
        Blank()
        Button('确定').buttonStyle(ButtonStyleMode.TEXTUAL).enabled(this.provinces.length > 0)
          .onClick(() => { this.accept(); })
      }.width('100%')
    }.width('100%')
  }
}