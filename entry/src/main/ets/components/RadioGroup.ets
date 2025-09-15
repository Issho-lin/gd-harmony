export  interface RadioOptions { label: string; value: string; }

@Component
export default struct RadioGroup {
  @Require @Prop options: RadioOptions[] = [];
  @Require @Prop group: string;
  @Require @Prop value: string;
  @Require onChange: (v: string) => void = (_v: string) => {}

  build() {
    Row() {
      ForEach(this.options, (item: RadioOptions) => {
        Row() {
          Radio({ group: this.group, value: item.value })
            .checked(this.value === item.value)
            .radioStyle({
              checkedBackgroundColor: '#EA6732'
            })
            .onChange((isChecked: boolean) => {
              if (isChecked) {
                this.value = item.value
              }
            })
            .width(16)
            .height(16)
          Text(item.label)
            .fontSize(14)
        }
        .onClick(() => {
          this.value = item.value
        })
      }, (item: RadioOptions) => `${item.value}`)
    }
    .width('100%')
    .justifyContent(FlexAlign.SpaceEvenly)
  }
}