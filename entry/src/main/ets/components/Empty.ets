@Component
export default struct Empty {
  @Prop desc: string = '暂无数据'
  build() {
    Column() {
      Image($r('app.media.empty'))
        .width(141)
        .height(83)
      Text(this.desc)
        .lineHeight(22)
        .fontSize(13)
        .fontColor('#707070')
    }
    .height('80%')
    .justifyContent(FlexAlign.Center)
    // .alignItems(HorizontalAlign.Center)
  }
}