import BottomSheet, { SheetHeader } from './BottomSheet'
import Empty from './Empty'
import { JSON } from '@kit.ArkTS'

interface Option { label: string, value: number | string }
type Value = number | string | number[] | string[]
export interface PickerChildProps { label: string, placeholder?: string, open: () => void }

@Component
export default struct Picker {
  @Prop placeholder: string = '请选择';
  @Prop @Watch('getLabel') value: Value | undefined = undefined;
  @Prop @Watch('getList') options: Option[] | Option[][] = [];
  @Prop disabled: boolean = false;
  @Prop clearable: boolean = false;
  @Prop arrowIcon?: string = '\ue608';
  @Prop arrowSize?: number = 7;
  @Prop arrowColor?: string = '#333333';
  onChange?: (v?: Value) => void
  onSelect?: (v: Value) => void
  onOpen?: () => void

  @State visible: boolean = false;
  @State @Watch('getValue') current: number[] = [];
  @State list: Option[][] = [];
  @State _value: Value | undefined = undefined;
  @State label: string = '';
  @State range: string[][] = [];

  @Prop customStyle: boolean = false;
  @Builder customBuilder(_$$: PickerChildProps) {};
  @BuilderParam children: ($$: PickerChildProps) => void = this.customBuilder;

  public getList() {
     if (!this.options.length) {
       this.list = []
       this.range = []
     } else if ((this.options as Option[][]).every((item) => Array.isArray(item))) {
       this.list = this.options as Option[][]
       this.range = this.list.map((item) => item.map(o => o.label))
     } else {
       this.list = [this.options as Option[]]
       this.range = this.list.map((item) => item.map(o => o.label))
     }
     console.log('picker_options', JSON.stringify(this.options))
     console.log('picker_range', JSON.stringify(this.range))
  }

  public getValue() {
    console.log('current length', this.current.length, JSON.stringify(this.list), this.current[0])
    if (!this.current.length) {
      this._value = undefined
    } else if (this.current.length === 1) {
      // this._value = this.list[0][this.current[0]].value
    } else {
      this._value = this.current.map((o, i) => {
        const length = this.list[i].length - 1
        if (o > length) {
          return this.list[i][length].value
        }
        return this.list[i][o].value
      }) as number[]
    }
  }

  public getLabel() {
    if (this.value !== 0 && !this.value) {
      this.label = ''
    } else if (!Array.isArray(this.value)) {
      this.label = this.list[0].find((o) => `${o.value}` === `${this.value}`)?.label as string
    } else {
      this.label = (this.value as string[]).map((item, i) => this.list[i].find(o => `${o.value}` === `${item}`)?.label)
        .filter(item => item)
        .join('/')
    }
  }

  private onConfirm() {
    this.visible = false
    this.onChange?.(this._value)
  }

  private onClear() {
    this.visible = false
    this.current = []
    this.onChange?.()
  }

  private open() {
    if (this.disabled) {
      return
    }
    this.visible = true
    console.log('picker_open', JSON.stringify(this.value), JSON.stringify(this.current), JSON.stringify(this.options))
    if (this.value !== 0 && !this.value) {
      if (this.options.length && (this.options as Option[][]).every(item => Array.isArray(item))) {
        this.current = this.options.map(() => 0)
      } else if (this.options.length) {
        console.log('------')
        this.current = [0]
      } else {
        this.current = []
      }
    } else if (Array.isArray(this.value)) {
      this.current = (this.value as string[]).map((v, idx) => this.list[idx].findIndex(o => `${o.value}` === `${v}`))
    } else {
      const index = this.list[0].findIndex(o => `${o.value}` === `${this.value}`)
      this.current = [index]
    }
    console.log('picker_open_current', JSON.stringify(this.current))
    this.onOpen?.()
  }

  @Builder picker() {
    SheetHeader({
      clearable: this.clearable,
      onClear: (): void => this.onClear(),
      onConfirm: (): void => this.onConfirm(),
      onClose: (): void => { this.visible = false }
    })
     Column() {
       if (this.range.length > 0) {
         TextPicker({ range: this.range, selected: this.current.length ? this.current : [0, 0, 0] })
           .onChange((_value: string | string[], index: number | number[]) => {
             console.log('picker_value', JSON.stringify(index))
             if (typeof index === 'number') {
               this.current = [index]
             } else {
               this.current = index
             }
             this.onSelect?.(this.current)
           })
           .margin({ top: 20, bottom: 20 })
           .width('100%')
           .divider({ color: '#F1F1F1',  strokeWidth: 1, startMargin: 10, endMargin: 10, })
           .textStyle({ font: { size: 13 } })
           .selectedTextStyle({ font: { size: 16 }, color: '#EB694B' })
       } else {
         Empty()
       }
     }
     .width('100%')
     .height(200)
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
    .height(120)
    .onClick(() => {
      this.open()
    })
  }
}