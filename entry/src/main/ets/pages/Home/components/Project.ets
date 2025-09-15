import { router } from "@kit.ArkUI"

@Component
export default struct Project {
  @StorageLink('projectName') projectName: string = '';
  build() {
    Row({ space: 6 }) {
      Text('\ue613')
        .align(Alignment.Center)
        .fontSize(16)
        .fontFamily('iconFont')
        .fontColor(Color.White)
      Text(this.projectName)
        .fontSize(13)
        .fontColor(Color.White)
      Text('\ue608')
        .align(Alignment.Center)
        .fontSize(8)
        .fontFamily('iconFont')
        .fontColor(Color.White)
    }
    .width('100%')
    .justifyContent(FlexAlign.End)
    .padding({ right: 8 })
    .zIndex(2)
    .onClick(() => {
      router.pushUrl({ url: 'pages/Project' })
    })
  }
}