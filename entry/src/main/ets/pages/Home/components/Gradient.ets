@Builder
export default function Gradient() {
  Stack({ alignContent: Alignment.Bottom }) {
    Column() {
      Row()
        .width('100%')
        .height('240lpx')
        .backgroundColor('#F5F7FC')
        .position({ x: 0, y: '154lpx' })
        .rotate({ x: 1000, y: 0, z: 0, centerX: '50%', centerY: '100%', angle: 75, perspective: 0 })
        .zIndex(0)
    }
  }
  .linearGradient({ angle: 180, colors: [['#E95532', 0], ['#FEB4A4', 1]], direction: GradientDirection.Bottom })
  .width('100%')
  .height('392lpx')
  .position({ x: 0, y: 0 })
  .expandSafeArea()
}