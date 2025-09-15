import NavLayout from '../layouts/NavLayout'
import { getSubMenuAuthenticationApi } from '../api/common'
import { MenuMap } from '../constants/menu'
import { router } from '@kit.ArkUI';
import { ResSubMenuAuthentication } from '../api/types/common';

@Component
export default struct Application {
  @Prop resId: string = '';
  @StorageLink('projectId') projectId: number = 0;
  @State resMenu: ResSubMenuAuthentication[] = [];

  aboutToAppear(): void {
    if (!this.resId || !this.projectId) {
      return
    }
    this.getMenu()
  }

  private async getMenu() {
    const res = await getSubMenuAuthenticationApi({
      projectId: this.projectId,
      parentId: this.resId
    })
    if (res.code === 200) {
      this.resMenu = res.data
    }
  }


  @Builder children() {
    Column() {
      ForEach(this.resMenu, (item: ResSubMenuAuthentication) => {
        Row() {
          Text(item.resName)
            .fontColor('#333333')
            .fontSize(16)
            .fontWeight(600)
            .zIndex(2)
          Row()
            .width(71)
            .height(9)
            .opacity(0.65)
            .linearGradient({ angle: 270, colors: [['#ED6546', 0], ['#8cffffff', 1]], direction: GradientDirection.Bottom })
            .position({ left: 0, bottom: 0 })
        }
        .width('100%')
        .margin({ bottom: 13 })
        if (item.children?.length > 0) {
          Flex({ wrap: FlexWrap.Wrap }) {
            ForEach(item.children, (i: ResSubMenuAuthentication, idx: number) => {
              Column() {
                Row() {
                  Image($r(`app.media.${i.resCode}`))
                    .height(28)
                }
                .alignItems(VerticalAlign.Center)
                .justifyContent(FlexAlign.Center)
                .width(50)
                .height(50)
                .backgroundColor('#FEF3F1')
                .borderRadius(8)
                .margin({ bottom: 13 })
                Text(i.resName)
                  .fontSize(14)
                  .fontColor('#333333')
              }
              .width('25%')
              .margin({ top: idx > 3 ? 22 : 0 })
              .onClick(() => {
                const url: string = MenuMap[i.resCode]
                if (url) {
                  router.pushUrl({ url })
                }
              })
            })
          }
          .backgroundColor(Color.White)
          .borderRadius(10)
          .padding({ top: 20, bottom: 20, left: 10, right:10 })
          .margin({ bottom: 16 })
          .shadow({ radius: vp2px(10), offsetX: vp2px(2), offsetY: vp2px(2), color: '#66dbdbdb' })
        }
      })
    }
    .padding({ left: 14, right: 14 })
  }
  build() {
    NavLayout({
      title: '应用',
      showBack: false,
      children: (): void => { this.children() },
      onRefreshing: (): Promise<void> => this.getMenu()
    })
      .expandSafeArea()
      .linearGradient({ angle: 180, colors: [['#E4EBF8', 0], ['#8cffffff', 1]], direction: GradientDirection.Bottom })
  }
}