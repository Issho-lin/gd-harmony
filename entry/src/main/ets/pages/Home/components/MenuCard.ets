import { getSubMenuAuthenticationApi } from '../../../api/common'
import { ResSubMenuAuthentication } from '../../../api/types/common';
import { MenuMap } from '../../../constants/menu';
import { router } from '@kit.ArkUI';

@Component
export default struct MenuCard {
  @Prop resId: string = '';
  @StorageLink('projectId') projectId: number = 0;
  @State resMenu: ResSubMenuAuthentication[] = [];

  aboutToAppear(): void {
    if (!this.resId || !this.projectId) {
      return
    }
    getSubMenuAuthenticationApi({
      projectId: this.projectId,
      parentId: this.resId
    }).then(res => {
      if (res.code === 200) {
        this.resMenu = res.data
      }
    })
  }
  build() {
    Flex({ wrap: FlexWrap.Wrap }) {
      ForEach(this.resMenu, (item: ResSubMenuAuthentication) => {
        Column() {
          Row() {
            Image($r(`app.media.${item.resCode}`))
              .height(28)
          }
          .alignItems(VerticalAlign.Center)
          .justifyContent(FlexAlign.Center)
          .width(50)
          .height(50)
          .backgroundColor('#FEF3F1')
          .borderRadius(8)
          .margin({ bottom: 13 })
          Text(item.resName)
            .fontSize(14)
            .fontColor('#333333')
        }
        .width('25%')
        .onClick(() => {
          const url: string = MenuMap[item.resCode]
          if (url) {
            router.pushUrl({ url })
          }
        })
      })
    }
    .backgroundColor(Color.White)
    .borderRadius(10)
    .padding({ top: 15, bottom: 15, left: 8 })
  }
}