import { promptAction } from '@kit.ArkUI'
import BottomSheet from '../../../components/BottomSheet'
import Store from '../../../store'

@Component
export default struct Privacy {
  @Link visible: boolean
  @State agree: boolean = false
  private onAgree() {
    if (!this.agree) {
      promptAction.showToast({
        message: '请勾选同意隐私政策',
        duration: 1500
      })
      return
    }
    this.visible = false
    Store.set('agreePrivacy', this.agree)
  }
  private onDisagree() {
    promptAction.showToast({
      message: '请勾选同意《隐私政策和用户协议》后登录',
      duration: 1500
    })
  }
  @Builder children() {
    Column() {
      Row() {
        Checkbox()
          .select(this.agree)
          .onChange(v => this.agree = v)
          .shape(CheckBoxShape.ROUNDED_SQUARE)
          .selectedColor('#EA6732')
          .width(16)
          .height(16)
          .borderRadius(0)
        Text('我已仔细阅读并同意')
          .fontColor('#222222')
          .fontSize(14)
          .onClick(() => this.agree = !this.agree)
        Text('《隐私政策和用户协议》')
          .fontColor('#ED6444')
          .fontSize(14)
      }
      .padding({ top: 20 })
      Button('同意并授权')
        .width(303)
        .height(42)
        .linearGradient({ angle: 168, colors: [['#F6A391', 0], ['#ED6444', 1]], direction: GradientDirection.Right })
        .margin({ top: 22 })
        .fontSize(14)
        .onClick(() => {
          this.onAgree()
        })
      Button('不同意')
        .width(303)
        .height(42)
        .fontColor('#BFBFBF')
        .backgroundColor(Color.White)
        .fontSize(14)
        .margin({ top: 16 })
        .border({ width: 1, color: '#E6E6E6' })
        .onClick(() => {
          this.onDisagree()
        })
    }
  }
  build() {
    BottomSheet({ visible: this.visible }) {
      this.children()
    }
  }
}
