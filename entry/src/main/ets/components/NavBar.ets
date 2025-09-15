import { router } from "@kit.ArkUI";

@Component
export default struct NavBar {
  @Prop title: string = '';
  @Prop showBack?: boolean = true;
  build() {
    Row() {
      if (this.showBack) {
        Text('\ue685')
          .fontSize(16)
          .fontColor('#333333')
          .fontFamily('iconfont')
          .fontWeight(600)
          .height('100%')
          .position({ left: 0 })
          .padding({ left: 14, right: 14 })
          .onClick(() => {
            router.back()
          })
      }
      Text(this.title)
        .fontColor('#333333')
        .fontSize(16)
        .fontWeight(600)
    }
    .width('100%')
    .height(54)
    .justifyContent(FlexAlign.Center)
  }
}