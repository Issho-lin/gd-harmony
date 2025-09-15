import { router } from "@kit.ArkUI"

export interface DataItem { label: string, value: string }
export interface InnerCardProps { data: DataItem[] }

@Builder
export function Header(text: string) {
  Row() {
    Text(text)
      .fontColor('#333333')
      .fontWeight(600)
      .lineHeight(22)
      .fontSize(16)
      .width('100%')
  }
}

@Builder
export function InnerCard(props: InnerCardProps) {
  Column() {
    ForEach(props.data, (item: DataItem, index: number) => {
      Row() {
        Label(item.label)
        Value(item.value)
      }
      .width('100%')
      .alignItems(VerticalAlign.Top)
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ top: index > 0 ? 8 : 0 })
    }, (item: DataItem) => item.label)
  }
  .width('100%')
  .backgroundColor('#FCFBFE')
  .borderRadius(7)
  .margin({ top: 10 })
  .padding({ left: 13, right: 13, top: 15, bottom: 15 })
}

@Builder
export function Label(text: string, required?: boolean) {
  Row() {
    if (required) {
      Text('*')
        .fontColor('#f00')
        .margin({ right: 6 })
    }
    Text(text)
      .fontSize(14)
      .fontColor('#6e333333')
      .lineHeight(20)
  }
}

@Builder
export function Value(text: string) {
  Text(text)
    .fontSize(14)
    .fontColor('#333333')
    .width(180)
    .lineHeight(20)
    .textAlign(TextAlign.End)
}

@Builder
export function ButtonToTrack() {
  Row() {
    Button('查看工单轨迹')
      .width(195)
      .height(38)
      .borderRadius(19)
      .backgroundColor('#F2F9FF')
      .fontColor('#4879E1')
      .fontSize(14)
      .margin({ top: 15 })
      .onClick(() => {
        router.pushUrl({ url: 'pages/Project' })
      })
  }
}