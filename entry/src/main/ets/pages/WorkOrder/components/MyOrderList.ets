import { ReqMyOrder, ResMyOrder } from "../../../api/types/workOrder";
import { getMyOrderApi } from "../../../api/workOrder";
import { ListView } from "../../../components";
import { ListViewController } from "../../../components/ListView";
import Card from './Card'
import { emitter } from "@kit.BasicServicesKit";
import { EmitterEventId } from "../../../constants/events";

@Component
export default struct MyOrderList {
  @StorageProp('projectId') projectId: number = 0;
  @Require @Prop orderType: number = 0;
  @Prop @Watch('onSearch') handleFlag: string = '';
  @Prop @Watch('onSearch') timeType: string = '';
  @State dataList: ResMyOrder[] = [];
  @State total: number = 0;
  @StorageLink('pageEventId') pageEventId: number = 0;

  private listViewController: ListViewController = new ListViewController();

  aboutToAppear(): void {
    this.getList(1)
    this.pageEventId = EmitterEventId.WORK_ORDER_MY_LIST
    emitter.on({ eventId: this.pageEventId }, () => {
      this.refresh()
    })
  }
  aboutToDisappear(): void {
    emitter.off(this.pageEventId)
  }
  private async getList(pageNum: number) {
    if (!this.projectId || !this.orderType) {
      return
    }
    const params: ReqMyOrder = {
      projectId: this.projectId,
      myAppWorkOrderType: this.orderType,
      pageNum,
      pageSize: 5
    }

    if (this.handleFlag) {
      params.handleFlag = Number(this.handleFlag)
    }
    if (this.timeType) {
      params.timeType = Number(this.timeType)
    }
    const res = await getMyOrderApi(params)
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

  public onSearch() {
    this.refresh()
  }

  private refresh() {
    this.listViewController.reset()
  }
  build() {
    Column() {
      ListView({
        controller: this.listViewController,
        total: this.total,
        count: this.dataList.length,
        onRefreshing: (): Promise<void> => this.getList(1),
        onLoadMore: (pageNum: number): Promise<void> => this.getList(pageNum),
      }) {
        ForEach(this.dataList, (item: ResMyOrder) => {
          ListItem() {
            Card({ data: item, pool: true, onSuccess: () => { this.refresh() } })
          }
          .padding({ left: 12, right: 12 })
          .margin({ bottom: 12 })
        }, (item: ResMyOrder) => `${item.id}`)
      }
    }
    .height('100%')
  }
}