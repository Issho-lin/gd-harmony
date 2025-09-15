import { BottomSheet, Tree } from '.'
import { getAllTreeNode } from '../utils/tool';
import { SheetHeader } from './BottomSheet';
import { TreeNodeBean } from './Tree';

export interface ChildProps { label: string, placeholder?: string, open: () => void }

@ComponentV2
export default struct TreeSelector {
  @Param data:Array<TreeNodeBean> = [];
  @Param disabled: boolean = false;
  @Param mode: 'simple' | 'multiple' = 'multiple';
  @Param customStyle: boolean = false;
  @Param placeholder: string = '请选择';
  @Param value?: string[] = [];
  @Param arrowIcon?: string = '\ue608';
  @Param arrowSize?: number = 7;
  @Param arrowColor?: string = '#333333';
  @Builder customBuilder(_$$: ChildProps) {};
  @BuilderParam children: ($$: ChildProps) => void = this.customBuilder;
  @Local visible: boolean = false;
  @Local values: string[] = [];
  @Event onOpen?: () => void | Promise<void>
  @Event onChange?: (v: string[], item: TreeNodeBean[]) => void

  private getNodeMap() {
    const nodeList = getAllTreeNode(this.data)
    const nodeMap = new Map<string, TreeNodeBean>([])
    nodeList.forEach(item => {
      nodeMap.set(item.id, item)
    })
    return nodeMap
  }

  @Computed get label() {
    const nodeMap = this.getNodeMap()
    if (!this.value?.length) {
      return ''
    }
    const cur = nodeMap.get(this.value[0])?.name ?? ''
    if (this.value.length === 1) {
      return cur
    }
    return `${cur}（+${this.value.length - 1}）`
  }

  private async open() {
    if (this.disabled) {
      return
    }
    await this.onOpen?.()
    this.values = this.value as string[] ?? []
    this.visible = true
  }

  private onTreeChange(v: string[], _checked: boolean, _item: TreeNodeBean) {
    this.values = v
  }

  private onConfirm() {
    const nodeMap = this.getNodeMap()
    const checkedList = this.values.map(v => nodeMap.get(v) as TreeNodeBean)
    this.onChange?.(this.values, checkedList)
    this.visible = false
  }
  build() {
    Row() {
      if (this.customStyle) {
        this.children({ label: this.label, placeholder: this.placeholder, open: (): void => { this.open() } })
      } else {
        if (!this.label) {
          Text(this.placeholder)
            .fontSize(14)
            .fontColor('#bcbcbc')
        } else {
          Text(this.label)
            .fontSize(14)
            .fontColor('#333333')
        }
        Text(this.arrowIcon)
          .fontFamily('iconfont')
          .fontSize(this.arrowSize)
          .fontColor(this.arrowColor)
          .margin({ left: 8 })
      }
      BottomSheet({ visible: this.visible, onClose: () => { this.visible = false } }) {
        SheetHeader({
          clearable: false,
          onConfirm: (): void => this.onConfirm(),
          onClose: (): void => { this.visible = false }
        })
        Tree({ data: this.data, checkable: true, mode: this.mode, value: this.values, onChange: (v, checked, item) => { this.onTreeChange?.(v, checked, item) } })
          .height('40%')
      }
    }
    // .width('100%')
    .onClick(() => { this.open() })
  }
}