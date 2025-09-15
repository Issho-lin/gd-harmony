import { generateMapToOptions } from '../utils/tool'
import dayjs, { Dayjs } from 'dayjs'
import BottomSheet, { SheetHeader } from './BottomSheet'
import Picker, { PickerChildProps } from './Picker'

export interface DatePickerChangeProps { start?: string; end?: string }
export interface DateOptions { label: string, value: number }
export interface TabOptions  { label: string, value: string | number }
export interface CustomChildProps { label: string, open: () => void, placeholder: string }

const tabsMap = new Map([
  [1, '当天'],
  [2, '近7天'],
  [3, '近30天'],
  [4, '近1年'],
])

const tabsData = generateMapToOptions(tabsMap)

@Component
export default struct DateRangePicker {
  @Prop clearable: boolean = true;
  @Prop placeholder: string = '选择日期';
  onChange?: (v?: DatePickerChangeProps) => void

  @State visible: boolean = false;
  @State timeType?: number = undefined;
  @State startDate?: number[] = undefined;
  @State endDate?: number[] = undefined;
  @State @Watch('onStartPick') startPickVal: number[] = [0, 0, 0];
  @State @Watch('onEndPick') endPickVal: number[] = [0, 0, 0];
  @State startOptions: DateOptions[][] = [];
  @State endOptions: DateOptions[][] = [];
  @State label: string = '';

  private getDateOptions(pickVal: number[]) {
    const months: number[] = Array.from(Array(12))
    const curYear = new Date().getFullYear()
    const years = [curYear]
    for (let i = 1; i < 5; i++) {
      years.push(curYear + i)
      years.unshift(curYear - i)
    }
    const y = pickVal[0], m = pickVal[1]
    const d = new Date(years[y], m + 1, 0).getDate()
    const dates: number[] = Array.from(Array(d))

    return [
      years.map<DateOptions>((item) => ({ label: `${item}`, value: item })),
      months.map<DateOptions>((_, idx) => ({ label: `${idx + 1}月`, value: idx + 1 })),
      dates.map<DateOptions>((_, idx) => ({ label: `${idx + 1}日`, value: idx + 1 })),
    ]
  }

  public onStartPick() {
    this.startOptions = this.getDateOptions(this.startPickVal)
    console.log('startOptions---', JSON.stringify(this.startOptions))
  }

  public onEndPick() {
    this.endOptions = this.getDateOptions(this.endPickVal)
  }

  private onConfirm() {
    this.visible = false
    if (this.startDate && this.endDate) {
      const start = this.startDate.join('-')
      const end = this.endDate.join('-')
      const range = `${dayjs(start).format('YYYY.MM.DD')}~${dayjs(end).format('YYYY.MM.DD')}`
      this.label = this.timeType ? tabsMap.get(this.timeType) as string : range
      this.onChange?.({ start, end })
    } else {
      this.onChange?.()
    }
  }

  private onClear() {
    this.timeType = undefined
    this.startDate = undefined
    this.endDate = undefined
    this.startPickVal = [0, 0, 0]
    this.endPickVal = [0, 0, 0]
    this.visible = false
    this.label = ''
    this.onChange?.()
  }

  private open() {
    this.visible = true
    setTimeout(() => {
      this.onStartPick()
      this.onEndPick()
    }, 100)
  }

  private getDayValue(day: Dayjs) {
    return day.format('YYYY-MM-DD').split('-').map(item => Number(item))
  }

  private onChangeTab(item: TabOptions) {
    if (item.value === 1) {
    //   当天
      const curDay = this.getDayValue(dayjs())
      this.startDate = curDay
      this.endDate = curDay
    } else {
      const last = item.value === 4 ? dayjs().subtract(1, 'year') : dayjs().subtract(item.value === 2 ? 6 : 29, 'day')
      const start = this.getDayValue(last)
      const end = this.getDayValue(dayjs())
      this.startDate = start
      this.endDate = end
    }
    this.timeType = item.value as number
  }

  private onStartChange(v: number[]) {
    if (this.endDate && v > this.endDate) {
      this.startDate = this.endDate
      this.endDate = v
    } else {
      this.startDate = v
    }
    this.timeType = undefined
  }

  private onEndChange(v: number[]) {
    if (this.startDate && v < this.startDate) {
      this.endDate = this.startDate
      this.startDate = v
    } else {
      this.endDate = v
    }
    this.timeType = undefined
  }

  @Builder DatePicker($$: PickerChildProps) {
    Row() {
      Text('\ue621')
        .fontFamily('iconfont')
        .fontSize(14)
        .fontColor('#4a333333')
        .margin({ right: 5 })
      if ($$.label) {
        Text($$.label)
          .fontSize(14)
          .fontColor('#333333')
      } else {
        Text($$.placeholder)
          .fontSize(14)
          .fontColor('#4a333333')
      }
    }
    .width(146)
    .height(36)
    .padding({ left: 16 })
    .backgroundColor('#F5F5F6')
    .borderRadius(7)
    .alignItems(VerticalAlign.Center)
    .onClick(() => {
      $$.open()
    })
  }

  build() {
    Row() {
      if (!this.label) {
        Text(this.placeholder)
          .fontSize(14)
          .fontColor('#bcbcbc')
      } else {
        Text(this.label)
          .fontSize(14)
          .fontColor('#333333')
      }
      Text('\ue608')
        .fontFamily('iconfont')
        .fontSize(7)
        .fontColor('#333333')
        .margin({ left: 8 })
      BottomSheet({ visible: this.visible }) {
        SheetHeader({
          clearable: this.clearable,
          onClear: (): void => this.onClear(),
          onConfirm: (): void => this.onConfirm(),
          onClose: (): void => { this.visible = false }
        })
        Row() {
          ForEach(tabsData, (item: TabOptions) => {
            Text(item.label)
              .width(73)
              .padding({ top: 8, bottom: 8 })
              .textAlign(TextAlign.Center)
              .borderRadius(17)
              .border({ width: 1, color: this.timeType === item.value ? '#f89a84' : '#F5F5F6' })
              .backgroundColor(this.timeType === item.value ? '#ffefec' : '#F5F5F6')
              .fontSize(14)
              .fontColor(this.timeType === item.value ? '#ef6b4d' : '#333333')
              .margin({ left: 4, right: 4 })
              .onClick(() => { this.onChangeTab(item) })
          }, (item: TabOptions) => `${item.value}`)
        }
        .margin({ top: 24, bottom: 20 })
        Row() {
          Picker({
            options: this.startOptions,
            value: this.startDate,
            customStyle: true,
            placeholder: '开始日期',
            onChange: (v): void => this.onStartChange(v as number[]),
            onSelect: (v): void => { this.startPickVal = v as number[] },
            children: this.DatePicker,
          })
            .align(Alignment.Center)
          Divider()
            .width(11)
            .margin({ left: 7, right: 7 })
          Picker({
            options: this.endOptions,
            value: this.endDate,
            customStyle: true,
            placeholder: '结束日期',
            onChange: (v): void => this.onEndChange(v as number[]),
            onSelect: (v): void => { this.endPickVal = v as number[] },
            children: this.DatePicker
          })
            .align(Alignment.Center)
        }
      }
    }
    .height('100%')
    .onClick(() => {
      this.open()
    })
  }
}