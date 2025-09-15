import Loading from "./Loading";

@Component
export default struct Modal {
  @Prop title?: string = '';
  @Prop message?: string = '';
  @Prop cancelText?: string = '取消';
  @Prop confirmText?: string = '确定';
  @Prop confirmLoading?: boolean = false;

  @Builder customBuilder() {};
  @BuilderParam children: () => void = this.customBuilder;

  onCancel?: () => void;
  onConfirm?: () => void;

  build() {
    Column() {
      if (this.title) {
        Row() {
          Text(this.title)
            .fontColor('#333333')
            .fontSize(16)
            .fontWeight(600)
            .lineHeight(22)
            .margin({ bottom: 6 })
        }
      }
      if (this.message) {
        Row() {
          Text(this.message)
            .fontColor('#707070')
            .fontSize(14)
            .lineHeight(20)
        }
      }
      Row() {
        this.children()
      }
      Row() {
        Button(this.cancelText)
          .width(120)
          .height(42)
          .border({ width: 1, color: '#C5C6C9' })
          .backgroundColor(Color.White)
          .fontColor('#656565')
          .fontSize(14)
          .margin({ right: 10 })
          .onClick(() => this.onCancel?.())
        Button() {
          Row() {
            if (this.confirmLoading) {
              Loading()
            }
            Text(this.confirmText)
              .fontSize(14)
              .fontColor(Color.White)
          }
        }
          .width(120)
          .height(42)
          .width(120)
          .height(42)
          .backgroundColor(Color.White)
          .border({ width: 1, color: '#F6A391' })
          .linearGradient({
            angle: 168,
            direction: GradientDirection.Right,
            colors: [['#F6A391', 0], ['#ED6444', 1]]
          })
          .fontSize(14)
          .onClick(() => this.onConfirm?.())
      }
      .margin({ top: 22 })
    }
    .padding({ top: 26, bottom: 20, left: 16, right: 16 })
  }
}