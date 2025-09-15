import  { font, router } from '@kit.ArkUI';
import Store from '../store'

Store.init()

@Entry
@Component
struct Index {
  aboutToAppear(): void {
    font.registerFont({
      familyName: 'iconFont',
      familySrc: $rawfile('iconfont.ttf')
    })


    const token = Store.get('token')
    console.log('token---', token)
    if (!token) {
      router.replaceUrl({ url: 'pages/Login/Index' })
      return
    }
    const projectId = Store.get('projectId')
    console.log('projectId---', projectId)
    if (!projectId) {
      // 前往选择项目
      router.replaceUrl({ url: 'pages/Project' })
      return
    }
    router.replaceUrl({ url: 'pages/TabBar/Index' })
  }
  build() {
    Column() {
      Stack({ alignContent: Alignment.Bottom }) {
        Image($r('app.media.launch_bgi'))
          .width('100%')
          .height(228)
      }
      // .width('100%')
      .height('100%')
      .linearGradient({ angle: 180, colors: [['#E4EBF8', 0], ['#8cffffff', 1]], direction: GradientDirection.Bottom })
      .expandSafeArea()
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White)
    .expandSafeArea()
  }
}