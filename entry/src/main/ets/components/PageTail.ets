@ComponentV2
export struct PageTail {
  @Event onNext: () => void = () => {};

  build() {
    Row().width('100%').height(4).onVisibleAreaChange([0], (visible: boolean) => {
      if (visible) {
        this.onNext();
      }
    })
  }
}
