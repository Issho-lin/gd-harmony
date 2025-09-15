import BottomSheet from './BottomSheet'

export interface Action { key: string, label: string }

@ComponentV2
export default struct ActionSheet {
  @Consumer('showActionSheet') visible: boolean = false;
  @Param actions: Action[] = []
  @Event onClose?: () => void
  @Event onAction?: (key: string) => void
  build() {
    Row() {
      BottomSheet({ visible: this.visible, onClose: () => { this.visible = false } }) {
        Column() {
          ForEach(this.actions, (item: Action, index: number) => {
            Row() {
              Button(item.label)
                .buttonStyle(ButtonStyleMode.TEXTUAL)
                .type(ButtonType.Normal)
                .borderRadius(0)
                .width('100%')
                .height(56)
                .border({ width: { top: index > 0 ? 1 : 0 }, color: '#99edf4f8' })
                .fontWeight(400)
                .onClick(() => {
                  console.log('actionKey---', item.key, item.label)
                  this.onAction?.(item.key)
                })
            }
          }, (item: Action) => item.key)
          Row() {
            Button('取消')
              .buttonStyle(ButtonStyleMode.TEXTUAL)
              .type(ButtonType.Normal)
              .borderRadius(0)
              .width('100%')
              .height(46)
              .border({ width: { top: this.actions.length > 0 ? 4 : 0 }, color: '#edf4f8' })
              .fontColor('#333333')
              .fontWeight(400)
              .onClick(() => {
                this.visible = false
                this.onAction?.('cancel')
              })
          }
        }
      }
    }
  }
}