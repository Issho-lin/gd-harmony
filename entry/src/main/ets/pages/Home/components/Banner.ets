@Builder
export default function Banner() {
  Row() {
    Image($r('app.media.home_banner'))
      .width('100%')
      .margin({ top: 16 })
      .zIndex(1)
    Row()
      .width('100%')
      .height('240lpx')
      .borderRadius({
        bottomLeft: 19,
        bottomRight: 19
      })
      .linearGradient({ angle: 180, colors: [['#33f4957e', 0], ['#0df1785c', 1]], direction: GradientDirection.Bottom })
      .position({ left: 0, bottom: '-14lpx' })
      .rotate({ x: 1000, y: 0, z: 0, centerX: '50%', centerY: '100%', angle: 75, perspective: 0 })
      .zIndex(0)
  }
  .margin({ bottom: 18 })
}