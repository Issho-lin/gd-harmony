import BottomSheet, { SheetHeader } from './BottomSheet'
import Empty from './Empty'

interface Option<T = object | string | number> { label: string, value: number | string, extra?: T }
type Value = number | string | number[] | string[]
export interface ChildProps { label: string, placeholder?: string, open: () => void }

@ComponentV2
export default struct Selector {
  @Param options: Option[] = [];
  @Param value?: Value = undefined;
  @Param placeholder: string = '请选择';
  @Param mode: 'simple' | 'multiple' = 'simple';
  @Param showSearch: boolean = false;
  @Param disabled: boolean = false;
  @Param clearable: boolean = false;
  @Param arrowIcon?: string = '\ue608';
  @Param arrowSize?: number = 7;
  @Param arrowColor?: string = '#333333';
  @Local visible: boolean = false;
  @Local active: number | string = '';
  @Local checkedSet: Set<number|string> = new Set();
  @Local searchKey: string = '';

  @Param customStyle: boolean = false;
  @Builder customBuilder($$: ChildProps) {};
  @BuilderParam children: ($$: ChildProps) => void = this.customBuilder;

  @Event onOpen?: () => void
  @Event onChange?: (v?: Value, label?: string) => void

  private getLabel(v?: Value) {
    if (!v) {
      return ''
    } else if (!Array.isArray(v)) {
      return this.labelMap.get(v) ?? ''
    } else if (Array.isArray(v) && !v.length) {
      return ''
    } else {
      const name = this.labelMap.get(v[0]) ?? `${v[0]}`
      return v.length > 1 ? `${name}（+${v.length - 1}）` : name
    }
  }
  @Computed get list() {
    if (!this.searchKey) {
      return this.options
    }
    return this.options.filter(item => item.label.includes(this.searchKey.trim()))
  }
  @Computed get labelMap() {
    const map: Map<number|string, string> = new Map();
    this.options.forEach(item => {
      map.set(item.value, item.label)
    })
    return map
  }
  @Computed get label() {
    return this.getLabel(this.value)
  }

  private onConfirm() {
    if (this.mode === 'simple') {
      const label = this.getLabel(this.active)
      this.onChange?.(this.active, label)
    } else {
      const arr = Array.from(this.checkedSet) as string[] | number[]
      const label = this.getLabel(arr)
      this.onChange?.(arr, label)
    }
    this.visible = false
  }

  private onClear() {
    this.visible = false
    this.active = ''
    this.onChange?.()
  }

  private open() {
    if (this.disabled) {
      return
    }
    this.visible = true
    if (this.mode === 'simple') {
      this.active = this.value as number | string
    } else {
      this.checkedSet = new Set(this.value as string[])
    }
    this.onOpen?.()
  }

  public onSearch() {
    console.log('searchKey---', this.searchKey)
  }

  private onCheck(v: number | string) {
    if (this.mode === 'simple') {
      this.active = v
      return
    }
    if (this.checkedSet.has(v)) {
      this.checkedSet.delete(v)
    } else {
      this.checkedSet.add(v)
    }
  }

  @Builder picker() {
    SheetHeader({
      clearable: this.clearable,
      onClear: (): void => this.onClear(),
      onConfirm: (): void => this.onConfirm(),
      onClose: (): void => { this.visible = false }
    })
    if (this.showSearch) {
      Row() {
        Search()
          .onChange((v: string) => this.searchKey = v)
      }
      .width('100%')
      .height(60)
      .padding({ left: 16, right: 16 })
    }
    Column() {
      if (this.list.length > 0) {
        List() {
          ForEach(this.list, (item: Option) => {
            ListItem() {
              Row() {
                Text(item.label)
                  .fontSize(14)
                  .fontColor((this.mode === 'simple' ? this.active === item.value : this.checkedSet.has(item.value)) ? '#EF7255' : '#333333')
                if ((this.mode === 'simple' ? this.active === item.value : this.checkedSet.has(item.value))) {
                  Text('\ue631')
                    .fontFamily('iconfont')
                    .fontSize(16)
                    .fontColor('#EF7255')
                }
              }
              .width('100%')
              .height(46)
              .padding({ left: 24, right: 24 })
              .justifyContent(FlexAlign.SpaceBetween)
              .onClick(() => {
                this.onCheck(item.value)
              })
            }
          }, (item: Option) => `${item.value}`)
        }
        .listDirection(Axis.Vertical)
        .scrollBar(BarState.Auto)
        .edgeEffect(EdgeEffect.Fade)
        .width('100%')
        .divider({ strokeWidth: 1, color: '#F1F1F1', startMargin: 10, endMargin: 10 })
      } else {
        Empty()
          .height('30%')
      }
    }
    .width('100%')
    .constraintSize({ maxHeight: '30%' })
    .justifyContent(this.list.length > 0 ? FlexAlign.Start : FlexAlign.Center)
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
        this.picker()
      }
    }
    .height('100%')
    .onClick(() => {
      this.open()
    })
  }
}