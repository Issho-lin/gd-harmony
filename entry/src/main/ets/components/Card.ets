@Component
export default struct Card {
  @Builder customBuilder() {};
  @BuilderParam children: () => void = this.customBuilder;

  build() {
    Column() {
      this.children()
    }
    .width('100%')
    .backgroundColor(Color.White)
    .borderRadius(7)
    .padding({ top: 16, bottom: 16, left: 18, right: 18 })
    .shadow({ radius: vp2px(10), offsetX: vp2px(2), offsetY: vp2px(2), color: '#66dbdbdb' })
    .margin({ bottom: 13 })
  }
}