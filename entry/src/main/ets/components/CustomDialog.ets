@CustomDialog
export default struct MyDialog {
  controller?: CustomDialogController
  @Builder customBuilder() {}
  @BuilderParam children: () => void = this.customBuilder

  build() {
    Column() {
      this.children()
    }
  }
}

@Builder
export function CustomDialogBuilder() {
  Column() {
    Row() {
      Text('退出')
    }
  }
}