@Component
export default struct SearchBox {
  @State searchKey: string = '';
  @Prop placeholder: string = '请输入关键字搜索'
  onSearch?: (v: string) => void;
  build() {
    Row() {
      TextInput({ placeholder: this.placeholder, text: $$this.searchKey })
        .borderRadius(8)
        .backgroundColor(Color.White)
        .layoutWeight(1)
        .fontSize(14)
        .placeholderFont({ size: 14 })
        .placeholderColor('#ccbcbcbc')
        .enterKeyType(EnterKeyType.Search)
        .onSubmit(() => {
          this.onSearch?.(this.searchKey)
        })
      Divider()
        .vertical(true)
        .color('#eeeeee')
        .height(24)
      Button() {
        Text('\ue630')
          .fontFamily('iconfont')
          .fontSize(18)
          .fontColor('rgb(163, 163, 163)')
          .width(40)
          .height('100%')
          .textAlign(TextAlign.Center)
      }
      .buttonStyle(ButtonStyleMode.NORMAL)
      .type(ButtonType.Normal)
      .borderRadius({ topRight: 8, bottomRight: 8 })
      .backgroundColor(Color.White)
      .onClick(() => { this.onSearch?.(this.searchKey) })
    }
    .borderRadius(6)
    .backgroundColor(Color.White)
    .shadow({ radius: vp2px(10), offsetX: vp2px(2), offsetY: vp2px(2), color: '#0d000000' })
  }
}