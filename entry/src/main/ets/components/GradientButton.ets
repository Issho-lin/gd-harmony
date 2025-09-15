import Loading from './Loading'

@Component
export default struct GradientButton {
  @Prop loading: boolean = false;
  @Prop text: string = '';
  onclick?: () => void;

  build() {
    Button({ stateEffect: !this.loading }) {
      Row() {
        if (this.loading) {
          Loading()
        }
        Text(this.text)
          .fontSize(14)
          .fontWeight(600)
          .fontColor(Color.White)
      }
    }
    .enabled(!this.loading)
    .width('100%')
    .height(42)
    .fontSize(14)
    .linearGradient({ angle: 168, colors: [['#F6A391', 0], ['#ED6444', 1]], direction: GradientDirection.Right })
    .onClick(() => { this.onclick?.() })
  }
}