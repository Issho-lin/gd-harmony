import NavBar from '../components/NavBar'
import { getUserProjectsApi, setUserDefaultProjectApi } from '../api/project'
import { router } from '@kit.ArkUI';
import ListView from '../components/ListView'
import { ResUserProjects } from '../api/types/project';

@Entry
@Component
struct Project {
  @State @Watch('onSearch') projectList: ResUserProjects[] = [];
  @State showList: ResUserProjects[] = [];
  @State refreshing: boolean = false;
  @State @Watch('onSearch') searchKey: string = '';
  @StorageLink('projectId') projectId: number = 0;
  @StorageLink('projectName') projectName: string = '';

  public onSearch() {
    if (!this.searchKey) {
      this.showList = this.projectList
    } else  {
      this.showList = this.projectList.filter(item => item.projectName.includes(this.searchKey))
    }
  }

  private async onChangeProject(id: number, name: string) {
    const res = await setUserDefaultProjectApi({ projectId: id })
    if (res.code === 200) {
      this.projectId = id
      this.projectName = name
      router.back({ url: 'pages/TabBar/Index' })
    }
  }

  private async getList() {
    const res = await getUserProjectsApi()
    if (res.code === 200) {
      this.projectList = res.data
    }
  }

  aboutToAppear(): void {
    this.getList()
  }
  build() {
    Column() {
      NavBar({ title: '选择项目' })
      Row() {
        Search()
          .onChange((v: string) => { this.searchKey = v })
      }
      .width('100%')
      .height(60)
      .padding({ left: 16, right: 16 })
      Column() {
        ListView({ total: this.showList.length, count: this.showList.length }) {
          ForEach(this.showList, (item: ResUserProjects, index: number) => {
            ListItem() {
              Row() {
                Text(item.projectName)
                  .fontSize(14)
                  .fontColor(this.projectId === item.projectId ? '#EF7255' : '#333333')
                if (this.projectId === item.projectId) {
                  Text('\ue631')
                    .fontFamily('iconfont')
                    .fontSize(16)
                    .fontColor('#EF7255')
                }
              }
              .width('100%')
              .height(46)
              .border({ width: { top: index > 0 ? 1 : 0 }, color: '#F1F1F1' })
              .padding({ left: 24, right: 24 })
              .justifyContent(FlexAlign.SpaceBetween)
              .backgroundColor(this.projectId === item.projectId ? '#0def7255' : Color.Transparent)
              .onClick(() => {
                this.onChangeProject(item.projectId, item.projectName)
              })
            }
          }, (item: ResUserProjects) => `${item.projectId}`)
        }
      }
      .width('100%')
      .height('calc(100% - 114vp)')
    }
    .height('100%')
    .expandSafeArea()
  }
}