@ObservedV2
export class TreeNodeBean<T = object> {
  parentId: string = ''
  id: string = ''
  @Trace expand: boolean = false
  name: string = ''
  @Trace child: Array<TreeNodeBean<T>> = []
  level: number = 1
  disabled?: boolean = false
  extra?: T | null

  constructor(parentId: string, id: string, name: string, level: number, extra: T | null = null, expand: boolean = false, disabled: boolean = false) {
    this.parentId = parentId;
    this.id = id;
    this.expand = expand;
    this.name = name;
    this.level = level;
    this.extra = extra;
    this.disabled = disabled;
  }
}

@ComponentV2
export default struct Tree {
  @Param data: Array<TreeNodeBean> = []
  @Param checkable?: boolean = false
  @Param mode: 'simple' | 'multiple' = 'multiple';
  @Param value?: string[] = []
  @Event onChange?: (v: string[], checked: boolean, item: TreeNodeBean) => void

  private onCheck(check: boolean, item: TreeNodeBean) {
    if (check) {
      const _value = this.mode === 'simple' ? [item.id] : [...(this.value ?? []), item.id]
      this.onChange?.(_value, check, item)
    } else {
      const values = this.value?.filter(v => v !== item.id) ?? []
      this.onChange?.(values, check, item)
    }
  }

  @Builder
  itemList(nodes: Array<TreeNodeBean>) {
    List() {
      ForEach(nodes,(item: TreeNodeBean) => {
        ListItem() {
          Column() {
            Row() {
              Row() {
                if (this.checkable) {
                  Checkbox()
                    .select(this.value?.includes(item.id))
                    .onChange(v => { this.onCheck(v, item) })
                    .shape(CheckBoxShape.ROUNDED_SQUARE)
                    .selectedColor('#EA6732')
                    .enabled(!item.disabled)
                    .width(16)
                    .height(16)
                    .borderRadius(0)
                    .backgroundColor(item.disabled ? '#59dddddd' : Color.Transparent)
                }
                Text(item.name)
                  .fontSize(14)
              }
              .layoutWeight(1)
              if (item.child && item.child.length > 0)  {
                Text(item.expand ? '-' : '+' )
                  .height(30)
                  .width(30)
                  .fontSize(16)
              }
            }
            .padding({ left: 10 })
            .border({ width: { bottom: 1 }, color: '#F1F1F1' })
            .height(46)
            .onClick(()=>{
              if (item.child && item.child.length > 0) {
                item.expand = !item.expand
              } else {

              }
            })
            if (item.expand && item.child && item.child.length > 0) {
              this.itemList(item.child)
            }
          }
          .padding({ left: 10, right: 0 })
          .margin(2)
        }
      })
    }
  }

  build() {
    Column() {
      this.itemList(this.data)
    }
    .height('100%')
    .width('100%')
  }
}