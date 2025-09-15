import NavBar from '../components/NavBar'

@Component
export default struct NavLayout {
  @Prop title?: string = '';
  @Prop showBack?: boolean = true;
  @Prop scrollHeight?: string = '';
  @Prop scrollBackgroundColor?: string = '';
  @Builder customBuilder() {};
  @BuilderParam children: () => void = this.customBuilder;
  @State refreshing: boolean = false;
  onRefreshing?: () => Promise<void>;

  @Builder ScrollBuilder() {
    Scroll() {
      Column() {
        this.children()
      }
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    }
    .width('100%')
    .height(this.scrollHeight ? this.scrollHeight : (this.title ? 'calc(100% - 54vp)' : '100%'))
    .scrollable(ScrollDirection.Vertical)
    .edgeEffect(EdgeEffect.Fade)
    .align(Alignment.TopStart)
    .scrollBar(BarState.Auto)
    .backgroundColor(this.scrollBackgroundColor)
  }

  build() {
    Column() {
      if (this.title) {
        NavBar({ title: this.title, showBack: this.showBack })
      }
      if (this.onRefreshing) {
        Refresh({ refreshing: $$this.refreshing }) {
          this.ScrollBuilder()
        }
        .onRefreshing(async () => {
          await this.onRefreshing?.()
          this.refreshing = false
        })
      } else {
        this.ScrollBuilder()
      }
    }
    .width('100%')
    .height('100%')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}