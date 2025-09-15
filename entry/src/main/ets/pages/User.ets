import NavLayout from '../layouts/NavLayout'
import { getSubMenuAuthenticationApi } from '../api/common'
import { getUserInfoApi } from '../api/user'
import { ResUserInfo } from '../api/types/user';
import { ResSubMenuAuthentication } from '../api/types/common';
import { promptAction, router } from '@kit.ArkUI';
import Modal from '../components/Modal';

@Component
export default struct User {
  @Prop resId: string = '';
  @StorageLink('projectId') projectId: number = 0;
  @State userInfo: ResUserInfo | null = null;
  @State resMenu: ResSubMenuAuthentication[] = [];
  @State dialogId: number = -1;
  @StorageLink('token') token: string = '';

  aboutToAppear(): void {
    getUserInfoApi().then(res => {
      if (res.code === 200) {
        this.userInfo = res.data
        console.log('userInfo---', JSON.stringify(this.userInfo))
      }
    })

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

  @Builder
  CustomDialogBuilder() {
    Modal({
      title: '退出登录',
      message: '确认退出当前账号吗？',
      onCancel: () => {
        promptAction.closeCustomDialog(this.dialogId)
      },
      onConfirm: () => {
        router.pushUrl({ url: 'pages/Login/Index' })
        router.clear()
        this.token = ''
        promptAction.closeCustomDialog(this.dialogId)
      }
    })
  }

  private logout() {
    promptAction.openCustomDialog({
      builder: () => { this.CustomDialogBuilder() },
      cornerRadius: 12
    }).then((id: number) => {
      this.dialogId = id
    })
  }

  build() {
    Column() {
      NavLayout() {
        Column() {
          Column() {
            if (this.userInfo?.headPhoto) {
              Image(this.userInfo.imagePath + this.userInfo.headPhoto)
                .width(68)
                .height(68)
                .border({ width: 4, color: Color.White, radius: 34 })
                .objectFit(ImageFit.Contain)
            }
            Text(this.userInfo?.realName)
              .margin({ top: 10 })
              .fontSize(19)
              .fontColor(Color.Black)
              .fontWeight(600)
              .lineHeight(27)
            Text(this.userInfo?.employeeCode)
              .lineHeight(19)
              .fontColor('#b0000000')
              .fontSize(13)
          }
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .margin({ top: 120 })
          Column() {
            ForEach(this.resMenu, (item: ResSubMenuAuthentication, index: number) => {
              Row() {
                Row() {
                  Row() {
                    Image($r(`app.media.${item.resCode}`))
                      .height(20)
                  }.width(24)
                  Text(item.resName)
                    .fontSize(13)
                    .fontColor('#333333')
                    .margin({ left: 6 })
                }
                Text('\ue687')
                  .fontSize(16)
                  .fontFamily('iconFont')
                  .fontColor('#bd999999')
              }
              .width('100%')
              .height(54)
              .justifyContent(FlexAlign.SpaceBetween)
              .border({ width: { top: index > 0 ? 1 : 0 }, color: '#F1F1F1' })
            })
          }
          .width('100%')
          .margin({ top: 30 })
          .padding({ left: 18, right: 18 })
          .borderRadius(8)
          .backgroundColor(Color.White)
          .shadow({ radius: vp2px(10), offsetX: vp2px(2), offsetY: vp2px(2), color: '#66dbdbdb' })
          Row() {
            Button('退出登录')
              .margin({ top: 36 })
              .width('100%')
              .height(40)
              .backgroundColor(Color.White)
              .fontColor('#EF7255')
              .fontSize(13)
              .border({ width: 1, color: '#EE6D4F', style: BorderStyle.Solid })
              .onClick(() => { this.logout() })
          }
          .width('100%')
          .padding({ left: 18, right: 18 })
        }
        .padding({ left: 14, right: 14, bottom: 20 })
      }
    }
      .width('100%')
      .height('100%')
      .expandSafeArea()
      .backgroundImage($r('app.media.user_bg'))
      .backgroundImageSize({ width: '100%', height: 196 })
      .linearGradient({ angle: 180, colors: [['#E4EBF8', 0], ['#8cffffff', 1]], direction: GradientDirection.Bottom })
  }
}