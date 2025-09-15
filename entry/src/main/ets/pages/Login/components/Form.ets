@Component
export default struct LoginForm {
  @Link username: string;
  @Link password: string;
  @Prop loading: boolean;

  onSubmit?: () => Promise<void>;

  private onChangeOtherAccount() {
    this.username = '';
    this.password = ''
  }

  build() {
    Column() {
      Image($r('app.media.logo'))
        .width(126)
        .margin({ top: 52, bottom: 25, left: 34 })
      Text('您好，')
        .lineHeight(34)
        .fontColor('#333333')
        .fontSize(19)
        .margin({ left: 40 })
      Text('欢迎登录天枢')
        .lineHeight(34)
        .fontColor('#333333')
        .fontSize(24)
        .margin({ left: 40 })
        .fontWeight(FontWeight.Bold)
      Row() {
        Column() {
          Row() {
            Image($r('app.media.ic_phone'))
              .width(16.55)
            TextInput({ placeholder: '请输入手机号', text: this.username })
              .placeholderColor('#69333333')
              .placeholderFont({ size: 14 })
              .backgroundColor(Color.Transparent)
              .layoutWeight(1)
              .onChange(v => this.username = v)
          }
          .padding({ left: 5, right: 5 })
          Row()
            .width('100%')
            .height(1)
            .backgroundColor('#2e979797')
            .margin({ top: 10, bottom: 10 })
          Row() {
            Image($r('app.media.ic_password'))
              .width(16.55)
            TextInput({ placeholder: '请输入密码', text: this.password })
              .type(InputType.Password)
              .placeholderColor('#69333333')
              .placeholderFont({ size: 14 })
              .backgroundColor(Color.Transparent)
              .layoutWeight(1)
              .showPasswordIcon(false)
              .onChange(v => this.password = v)
          }
          .padding({ left: 5, right: 5 })
        }
        .width(310)
        .height(140)
        .margin({ top: 26 })
        .padding({ left: 13, right: 13, top: 24, bottom: 24 })
        .borderRadius(6)
        .backgroundColor('#d9ffffff')
        .shadow({ radius: vp2px(10), offsetX: vp2px(2), offsetY: vp2px(2), color: '#66dbdbdb' })
        .justifyContent(FlexAlign.SpaceBetween)
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      Row() {
        Row() {
          Button('其他号码', { buttonStyle: ButtonStyleMode.TEXTUAL })
            .fontColor('#F0836B')
            .fontSize(14)
            .onClick(() => this.onChangeOtherAccount?.())
        }
        .width(310)
        .justifyContent(FlexAlign.End)
      }
      .margin({ top: 15 })
      .justifyContent(FlexAlign.Center)
      .width('100%')
      Row() {
        Button({ stateEffect: !this.loading }) {
          Row() {
            if (this.loading) {
              LoadingProgress().width(20).height(20).margin({ left: 12, right: 6 }).color(0xFFFFFF)
            }
            Text('登录')
              .fontSize(14)
              .fontWeight(600)
              .fontColor('#ffffff')
          }
          .alignItems(VerticalAlign.Center)
        }
        .width(310)
        .height(44)
        .zIndex(1)
        .linearGradient({ angle: 168, colors: [['#F6A391', 0], ['#ED6444', 1]], direction: GradientDirection.Right })
        .shadow({ radius: vp2px(30), offsetX: vp2px(4.14), offsetY: vp2px(9.31), color: '#80ee7a60' })
        .onClick(() => this.onSubmit?.())
      }
      .width('100%')
      .margin({ top: 114 })
      .justifyContent(FlexAlign.Center)
    }
    .alignItems(HorizontalAlign.Start)
  }
}