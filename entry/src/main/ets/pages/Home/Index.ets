import Gradient from './components/Gradient'
import Project from './components/Project'
import Banner from './components/Banner'
import MenuCard from './components/MenuCard'
import TodoList from './components/TodoList'

@Component
struct Home {
  @Prop resId: string = '';
  build() {
    Column() {
      Scroll() {
        Column() {
          Gradient()
          Column() {
            Project()
            Banner()
            MenuCard({ resId: this.resId })
            TodoList()
          }
          .width('100%')
          .padding({ left: 12, right: 12, top: 15, bottom: 20 })
        }
        .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F7FC')
      .scrollable(ScrollDirection.Vertical)
      .edgeEffect(EdgeEffect.Fade)
      .align(Alignment.TopStart)
      .scrollBar(BarState.Auto)
    }
    .height('100%')
    .backgroundColor('#ed6849')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}

export default Home