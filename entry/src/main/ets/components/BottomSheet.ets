import MyDialog from './CustomDialog'

@ComponentV2
export struct SheetHeader {
  @Param clearable: boolean = false;
  @Event onClose?: () => void;
  @Event onClear?: () => void;
  @Event onConfirm?: () => void;

  build() {
    Row(){
      Button('取消')
        .buttonStyle(ButtonStyleMode.TEXTUAL)
        .fontColor('#333333')
        .fontSize(14)
        .onClick(() => this.onClose?.())
      Row() {
        if (this.clearable) {
          Button() {
            Row() {
              Text('\ue62c')
                .fontFamily('iconfont')
                .fontSize(14)
                .fontColor('#80333333')
                .margin({ right: 4, bottom: 2 })
              Text('清除')
                .fontSize(14)
                .fontColor('#80333333')
            }
          }
          .padding({ left: 16, right: 16, top: 10, bottom: 10 })
          .buttonStyle(ButtonStyleMode.TEXTUAL)
          .onClick(() => this.onClear?.())
          Divider()
            .vertical(true)
            .height(20)
            .color('#80333333')
        }
        Button('确认')
          .buttonStyle(ButtonStyleMode.TEXTUAL)
          .fontColor('#EB694B')
          .fontSize(14)
          .onClick(() => this.onConfirm?.())
      }
    }
    .justifyContent(FlexAlign.SpaceBetween)
    .padding({ left: 16, right: 16 })
    .width('100%')
    .height(50)
    .border({ width: { bottom: 1 }, color: '#F4F4F4', style: BorderStyle.Solid })
  }
}

@ComponentV2
export default struct BottomSheet {
  // @Link @Watch('onVisible') visible: boolean;
  @Param visible: boolean = false;
  @Local showFlag: Visibility = Visibility.Visible;
  @Local translateY: number = 500;
  @Local duration: number = 300;
  @Builder customBuilder() {};
  @BuilderParam children: () => void = this.customBuilder;
  @Event onClose?: () => void;
  controller: CustomDialogController = new CustomDialogController({
    builder: MyDialog({
      children: () => { this.Sheet() },
    }),
    autoCancel: false,
    cancel: this.onClose,
    alignment: DialogAlignment.Bottom,
    customStyle: true,
    backgroundColor: Color.Transparent,
  })

  @Monitor('visible')
  public onVisible() {
    if (this.visible) {
      this.showFlag = Visibility.Visible
      this.translateY = 500
      this.controller.open()
    } else {
      this.showFlag = Visibility.Hidden
      this.translateY = 300
      setTimeout(() => {
        this.controller?.close()
      }, 300)
    }
  }

  @Builder Sheet() {
    Column() {
      this.children()
    }
    .width('100%')
    .padding({ bottom: 20 })
    .backgroundColor(Color.White)
    .borderRadius({ topLeft: 12, topRight: 12 })
    .visibility(this.showFlag)
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .transition(TransitionEffect.OPACITY.animation({ duration: this.duration, curve: Curve.EaseInOut })
      .combine(TransitionEffect.translate({ y: this.translateY })))
  }
  build() {}
}