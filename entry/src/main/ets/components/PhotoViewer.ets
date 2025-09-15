import MyDialog from "./CustomDialog";

@ComponentV2
export default struct PhotoViewer {
  @Require @Param visible: boolean = false;
  @Require @Param photoUris: string[] = [];
  @Require @Param current: number = 0;
  @Local showFlag: Visibility = Visibility.Visible;
  @Local duration: number = 300;
  @Event onClose?: () => void;
  controller: CustomDialogController = new CustomDialogController({
    builder: MyDialog({
      children: () => { this.Previewer() },
    }),
    autoCancel: true,
    cancel: this.onClose,
    alignment: DialogAlignment.Bottom,
    customStyle: true,
    backgroundColor: Color.Transparent,
  })

  @Monitor('visible')
  public onVisible() {
    if (this.visible) {
      this.controller.open()
    } else {
      setTimeout(() => {
        this.controller?.close()
      }, 300)
    }
  }

  private swiperController: SwiperController = new SwiperController()
  @Local objectFit: ImageFit = ImageFit.Contain;

  @Builder Previewer() {
    Column() {
      Swiper(this.swiperController) {
        ForEach(this.photoUris, (item: string) => {
          Image(item)
            .width('100%')
            .height('100%')
            .objectFit(this.objectFit)
            // .gesture(GestureGroup(GestureMode.Parallel,
            //   TapGesture({ count: 2, fingers: 1 })
            //     .onAction((event: GestureEvent) => {
            //       console.log('图片预览手势', '双击', JSON.stringify(event.fingerList))
            //     }),
            //   PinchGesture({ fingers: 2, distance: 0.1 })
            //     .onActionUpdate((_event: GestureEvent) => {
            //       console.log('图片预览手势', '双手捏合')
            //     })
            //     .onActionEnd(() => {
            //       console.log('图片预览手势', '双手捏合结束')
            //     }),
            //   PanGesture({ fingers: 1 })
            //     .onActionUpdate((_event: GestureEvent) => {
            //       console.log('图片预览手势', '拖动')
            //     })
            //     .onActionEnd(() => {
            //       console.log('图片预览手势', '拖动结束')
            //     }),
            // ))
        }, (_: string, index: number) => `${index}`)
      }
      .cachedCount(2)
      .index(this.current)
      .autoPlay(false)
      .indicator(Indicator.digit() // 设置数字导航点样式
        .top(64)
        .fontColor(Color.Gray)
        .selectedFontColor(Color.Gray)
        .digitFont({ size: 20, weight: FontWeight.Bold })
        .selectedDigitFont({ size: 20, weight: FontWeight.Normal }))
      .loop(true)
      .duration(1000)
      .itemSpace(0)
      .displayArrow(true, false)
    }
    .backgroundColor(Color.Black)
    .visibility(this.showFlag)
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Center)
    .onClick(() => { this.onClose?.() })
    .transition(TransitionEffect.OPACITY.animation({ duration: this.duration, curve: Curve.EaseInOut }))
  }

  build() { }
}