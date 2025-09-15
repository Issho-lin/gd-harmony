import { ResWorkOrderPool } from "../../../api/types/workOrder"
import { BUSINESS_CODE_ENUM, ORDER_SOURCE_MAP } from "../../../constants/workOrder";
import { router } from "@kit.ArkUI";
import ButtonGroup from './ButtonGroup'

interface DataItem { label: string, value: string }

@ComponentV2
export default struct Card {
  @Param @Require data: ResWorkOrderPool;
  @Param pool: boolean = false;
  @Local dialogId: number = -1;
  @Local loading: boolean = false;
  @Event onSuccess?: () => void;

  @Computed get dataItems(): DataItem[] {
    return [
      { label: '工单编号', value: this.data.workCode },
      { label: '报修人', value: this.data.createUser },
      { label: '报修人电话', value: this.data.initiatorMobile },
      { label: '地址', value: this.data.address },
      { label: '起单来源', value: ORDER_SOURCE_MAP.get(this.data.orderSource) ?? '--' }
    ]
  }
  @Computed get hasButton(): boolean {
    // 工单池里抢单
    if (this.pool && this.data.businessCode === BUSINESS_CODE_ENUM.GD_DJD && this.data.workFlowBusiness?.grabMode === 1) {
      return true
      // 维修工单中可关闭
    } else if (this.data.typeCode !== 'GJGD000002' && !!this.data.workFlowBusiness?.closed) {
      return true
      // 告警和维修都一样，如果是节点处理人，除了已关闭和已完成，其他的节点状态都有操作按钮
    } else {
      return !(this.data.businessCode === BUSINESS_CODE_ENUM.GD_CLOSED || this.data.businessCode === BUSINESS_CODE_ENUM.GD_END) && !!this.data.workFlowBusiness?.taskHandler
    }
  }

  private onNavigate() {
    if (this.data.typeCode === 'GJGD000002') {
      router.pushUrl({ url: 'pages/WorkOrder/alarm/Detail', params: { id: this.data.id, typeCode: this.data.typeCode, pool: this.pool } })
    } else {
      router.pushUrl({ url: 'pages/WorkOrder/repair/Detail', params: { id: this.data.id, typeCode: this.data.typeCode, pool: this.pool } })
    }
  }

  build() {
    Column() {
      Row() {
        Row() {
          Text(this.data.typeName)
            .padding({ left: 10, right: 10, top: 3, bottom: 3 })
            .fontSize(12)
            .fontColor('#8EC2F2')
            .backgroundColor('#30bcdfff')
            .borderRadius(12)
            .margin({ right: 3 })
          Text(this.data.businessName)
            .padding({ left: 10, right: 10, top: 3, bottom: 3 })
            .fontSize(12)
            .fontColor('#8EC2F2')
            .backgroundColor('#30bcdfff')
            .borderRadius(12)
        }
        Row() {
          Text('\ue621')
            .fontFamily('iconfont')
            .fontSize(13)
            .fontColor('#A3A3A3')
            .margin({ right: 3 })
          Text(this.data.createTime)
            .fontSize(12)
            .fontColor('#A3A3A3')
        }
      }
      .justifyContent(FlexAlign.SpaceBetween)
      .width('100%')
      Column() {
        ForEach(this.dataItems, (item: DataItem, index: number) => {
          Row() {
            Text(item.label)
              .fontSize(14)
              .fontColor('#6e333333')
              .lineHeight(20)
            Text(item.value)
              .fontSize(14)
              .fontColor('#333333')
              .width(200)
              .lineHeight(20)
              .textAlign(TextAlign.End)
              .maxLines(2)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
          }
          .width('100%')
          .alignItems(VerticalAlign.Top)
          .justifyContent(FlexAlign.SpaceBetween)
          .margin({ top: index > 0 ? 8 : 0 })
        }, (item: DataItem) => item.label)
      }
      .width('100%')
      .backgroundColor('#FCFBFE')
      .borderRadius(7)
      .margin({ top: 14, bottom: 14 })
      .padding(13)
      .onClick(() => { this.onNavigate() })
      if (this.hasButton) {
        ButtonGroup({
          typeCode: this.data.typeCode,
          businessCode: this.data.businessCode,
          orderId: this.data.id,
          pool: this.pool,
          workFlowBusiness: this.data.workFlowBusiness
        })
      }
    }
      .width('100%')
      .backgroundColor(Color.White)
      .borderRadius(7)
      .padding({ top: 13, bottom: 0, left: 14, right: 14 })
      .shadow({ radius: vp2px(10), offsetX: vp2px(2), offsetY: vp2px(2), color: '#66dbdbdb' })
  }
}