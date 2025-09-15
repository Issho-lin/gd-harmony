import TabItem from './components/TabItem'
import Home from '../Home/Index'
import Application from '../Application'
import User from '../User'
import { getMenuAuthenticationApi } from '../../api/common'
import { ResMenuAuthentication } from '../../api/types/common'
import { router } from '@kit.ArkUI'

@Entry
@Component
struct TabBar {
  @State activeIndex: number = 0;
  @State resMenu: ResMenuAuthentication[] = [];
  @State iconList: string[] = ['ic_home', 'ic_app', 'ic_user'];
  @Builder ContentBuilder(index: number, resId: string) {
    if (index === 0) {
      Home({ resId })
    } else if (index === 1) {
      Application({ resId })
    } else {
      User({ resId })
    }
  }

  aboutToAppear(): void {
    getMenuAuthenticationApi().then(res => {
      if (res.code === 200) {
        this.resMenu = res.data.resMenu.reverse()
      } else {
        router.pushUrl({ url: 'pages/Login/Index' })
        router.clear()
      }
    })
  }

  build() {
    Column() {
      Tabs({ index: this.activeIndex }) {
        ForEach(this.resMenu, (item: ResMenuAuthentication, index) => {
          TabContent() {
            this.ContentBuilder(index, item.resId)
          }
          .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
          .tabBar(TabItem({ text: item.resName, icon: this.iconList[index], index, active: this.activeIndex }))
        })
      }
      .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
      .barPosition(BarPosition.End)
      .barBackgroundColor(Color.White)
      .barHeight(68)
      .divider({ strokeWidth: 1, color: 'rgba(0, 0, 0, 0.05)' })
      .onChange((index) => {
        this.activeIndex = index
      })
      .align(Alignment.Top)
      .animationMode(AnimationMode.NO_ANIMATION)
      .scrollable(false)
    }
    .height('100%')
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}