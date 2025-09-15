import CryptoJS from '@ohos/crypto-js'
import LoginForm from './components/Form'
import { loginApi } from '../../api/login'
import { getUserDefaultProjectApi } from '../../api/project'
import Privacy from './components/Privacy'
import Store from '../../store'
import { promptAction, router } from '@kit.ArkUI'

@Entry
@Component
struct Login {
  @StorageLink('account') username: string = '';
  @StorageLink('password') password: string = '';
  @State loading: boolean = false;
  @State showPrivacy: boolean = false;
  @StorageLink('agreePrivacy') agreePrivacy: boolean = false;

  private async onLogin() {
    if (!this.username || !this.password) {
      promptAction.showToast({
        message: '请输入账号密码',
        duration: 1500,
      })
      return
    }
    this.loading = true
    const access: string = CryptoJS.MD5(this.password).toString().toUpperCase()
    const res = await loginApi({
      username: this.username,
      access,
      grant_type: 'app_password'
    })
    this.loading = false
    if (res.code !== 200) {
      return
    }
    Store.batchSet({
      token: res.access_token,
      account: this.username,
      password: this.password,
      userId: res.userId
    })
    promptAction.showToast({
      message: '登录成功',
      duration: 1500
    })
    const rst = await getUserDefaultProjectApi()
    if (rst.code === 200 && rst.data?.projectId) {
      Store.batchSet({
        projectId: rst.data.projectId,
        projectName: rst.data.projectName,
      })
    //   前往首页
      router.replaceUrl({ url: 'pages/TabBar/Index' })
    } else {
    //   前往项目选择
      router.replaceUrl({ url: 'pages/Project' })
    }

    console.log('login result：', res)
  }

  onPageShow(): void {
    setTimeout(() => {
      if (!Store.get('agreePrivacy')) {
        this.showPrivacy = true
      }
    }, 500)
  }

  build() {
    Scroll() {
      Column() {
        LoginForm({
          username: this.username,
          password: this.password,
          loading: this.loading,
          onSubmit: (): Promise<void> => this.onLogin()
        })
        Privacy({ visible: this.showPrivacy })
      }
    }
    .width('100%')
    .height('100%')
    .scrollable(ScrollDirection.Vertical)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
    .linearGradient({ angle: 180, colors: [['#F6F6F6', 0], ['#FFFFFF', 1]], direction: GradientDirection.Bottom })
    .backgroundImage($r('app.media.login_bgi'), ImageRepeat.NoRepeat)
    .backgroundImageSize(ImageSize.Contain)
    .backgroundImagePosition(Alignment.Bottom)
    .align(Alignment.TopStart)
  }
}