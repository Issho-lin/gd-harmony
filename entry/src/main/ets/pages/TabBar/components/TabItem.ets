interface Props {
  icon: string,
  text: string,
  index: number
  active: number
}

@Builder
export default function TabItem(props: Props) {
  Column() {
    Image($r(`app.media.${props.index === props.active ? `${props.icon}_selected` : props.icon}`))
      .width(25)
      .height(25)
      .objectFit(ImageFit.Contain)
    Text(props.text)
      .fontSize(12)
      .fontColor(props.index === props.active ? 'rgb(231, 88, 46)' : '#333333')
      .lineHeight(17)
      .margin({ top: 5 })
  }
  .padding({ top: 14 })
}