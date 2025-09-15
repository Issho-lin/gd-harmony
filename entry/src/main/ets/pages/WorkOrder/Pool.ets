import { NavBar, Selector, DateRangePicker, SearchBox, ListView } from '../../components'
import { DatePickerChangeProps } from '../../components/DateRangePicker'
import Card from './components/Card'
import { getBuildingListApi } from '../../api/common'
import { ListViewController } from '../../components/ListView'
import { getWorkOrderPoolPagesApi } from '../../api/workOrder'
import { ReqWorkOrderPoolPages, ResWorkOrderPool } from '../../api/types/workOrder'
import { emitter } from '@kit.BasicServicesKit'
import { EmitterEventId } from '../../constants/events'

interface Option {
  label: string
  value: number
}

@Entry
@Component
struct WorkOrderPool {
  @StorageProp('projectId') projectId: number = 0;
  @StorageProp('projectName') projectName: string = '';
  @State buildingList: Option[] = [];
  @State buildingId?: number = undefined;
  @State buildingName?: string = '';
  @State dataList: ResWorkOrderPool[] = [];
  @State total: number = 0;
  @State searchKey: string = '';
  @State dateRange?: DatePickerChangeProps = undefined;
  @StorageLink('pageEventId') pageEventId: number = 0;

  private listViewController: ListViewController = new ListViewController();

  onPageShow(): void {
    this.pageEventId = EmitterEventId.WORK_ORDER_POOL_LIST
  }

  aboutToAppear(): void {
    if (!this.projectId) {
      return
    }
    getBuildingListApi({ projectId: this.projectId }).then(res => {
      if (res.code === 200) {
        this.buildingList = res.data.map<Option>(item => ({
          label: item.name,
          value: item.id
        }))
      }
    })
    this.getList(1)
    emitter.on({ eventId: EmitterEventId.WORK_ORDER_POOL_LIST }, () => {
      this.refresh()
    })
  }

  aboutToDisappear(): void {
    emitter.off(EmitterEventId.WORK_ORDER_POOL_LIST)
  }

  private refresh() {
    this.listViewController.reset()
  }

  private async getList(pageNum: number) {
    if (!this.projectId) {
      return
    }
    const params: ReqWorkOrderPoolPages = {
      projectId: this.projectId,
      pageNum,
      pageSize: 5,
    }
    if (this.searchKey) {
      params.searchKey = this.searchKey
    }
    if (this.buildingName) {
      params.repairArea = `${this.projectName}/${this.buildingName}`
    }
    if (this.dateRange) {
      params.startTime = `${this.dateRange.start} 00:00:00`
      params.endTime = `${this.dateRange.end} 23:59:59`
    }
    const res = await getWorkOrderPoolPagesApi(params)
    if (res.code !== 200) {
      return
    }
    this.total = res.data.total
    if (pageNum === 1) {
      this.dataList = res.data.data
    } else {
      this.dataList.push(...res.data.data)
    }
  }

  build() {
    Column() {
      NavBar({ title: '工单池' })
      Column() {
        Row(){
          Selector({
            options: [...this.buildingList],
            showSearch: true,
            clearable: true,
            value: this.buildingId,
            placeholder: '选择地址',
            onChange: (v, label): void => {
              this.buildingId = v as number
              this.buildingName = label
              this.getList(1)
            }
          })
            .width('50%')
            .align(Alignment.Center)
          DateRangePicker({ onChange: (v?: DatePickerChangeProps): void => {
            this.dateRange = v
            this.getList(1)
          } })
            .width('50%')
            .align(Alignment.Center)
        }
        .width('100%')
        .height(40)
        .backgroundColor(Color.White)
        .shadow({ radius: vp2px(6), offsetX: vp2px(2), offsetY: vp2px(2), color: '#08000000' })
        .border({ width: { top: 1 }, color: '#0d000000' })
        Row() {
          SearchBox({
            placeholder: '输入提单人姓名/工单编号/内容/详细地址查询',
            onSearch: (v): void => {
              this.searchKey = v
              this.getList(1)
            }
          })
        }
        .height(40)
        .padding({ left: 12, right: 12 })
        .margin({ top: 16 })
        .backgroundColor('#F3F5FA')
        Column() {
          ListView({
            controller: this.listViewController,
            total: this.total,
            count: this.dataList.length,
            onRefreshing: (): Promise<void> => this.getList(1),
            onLoadMore: (pageNum: number): Promise<void> => this.getList(pageNum),
          }) {
            ForEach(this.dataList, (item: ResWorkOrderPool) => {
              ListItem() {
                Card({ data: item, pool: true, onSuccess: () => { this.refresh() } })
              }
              .padding({ left: 12, right: 12 })
              .margin({ bottom: 12 })
            }, (item: ResWorkOrderPool) => `${item.id}`)
          }
        }
        .width('100%')
        .height('calc(100% - 124vp)')
        .justifyContent(FlexAlign.Start)
        .padding({ top: 16 })
      }
      .backgroundColor('#F3F5FA')
    }
    .width('100%')
    .height('100%')
    .expandSafeArea()
  }
}