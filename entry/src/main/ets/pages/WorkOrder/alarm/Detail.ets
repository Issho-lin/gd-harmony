import NavLayout from '../../../layouts/NavLayout'
import { ButtonToTrack, Header, InnerCard, Label } from '../components/DetailBuilder'
import { router } from '@kit.ArkUI';
import { getAlarmOrderDetailApi } from '../../../api/workOrder';
import { HandleAttachment, HandleDetail, ResAlarmOrderDetail, WorkFlowBusiness } from '../../../api/types/workOrder';
import Store from '../../../store';
import { EmitterEventId } from '../../../constants/events';
import { emitter } from '@kit.BasicServicesKit';
import { BUSINESS_CODE_ENUM } from '../../../constants/workOrder';
import ButtonGroup from '../components/ButtonGroup';
import { PhotoViewer } from '../../../components';

interface RouterParams { id: number, typeCode: string, pool: boolean }
interface DataItem { label: string, value: string }

@Entry
@ComponentV2
struct AlarmOrderDetail {
  @Local orderId: number = 0;
  @Local typeCode: string = '';
  @Local pool: boolean = false;
  @Local detailData: ResAlarmOrderDetail | null = null;
  @Local showPhotoViewer: boolean = false;
  @Local curPhotoIdx: number = 0;
  @Local photoUris: string[] = [];

  @Computed get workFlowBusiness(): WorkFlowBusiness | null {
    return this.detailData?.workFlowBusiness ?? null
  }

  @Computed get hasButton(): boolean {
    // 工单池里抢单
    if (this.pool && this.workFlowBusiness?.businessCode === BUSINESS_CODE_ENUM.GD_DJD && this.workFlowBusiness?.grabMode === 1) {
      return true
      // 维修工单中可关闭
    } else if (!!this.workFlowBusiness?.closed) {
      return true
      // 告警和维修都一样，如果是节点处理人，除了已关闭和已完成，其他的节点状态都有操作按钮
    } else {
      return !(this.workFlowBusiness?.businessCode === BUSINESS_CODE_ENUM.GD_CLOSED || this.workFlowBusiness?.businessCode === BUSINESS_CODE_ENUM.GD_END) && !!this.workFlowBusiness?.taskHandler
    }
  }

  @Computed get personInfo(): DataItem[] {
    if (!this.detailData) {
      return []
    }
    return [
      { label: '发起人', value: this.detailData.initiatorVO?.initiatorName },
      { label: '发起时间', value: this.detailData.alarmDetailsInfoVO?.createTime }
    ]
  }

  @Computed get contentInfo(): DataItem[] {
    if (!this.detailData) {
      return []
    }
    const alarmInfo = this.detailData.alarmInfo
    return [
      { label: '告警属性', value: alarmInfo?.alarmPropertyName },
      { label: '告警等级', value: alarmInfo?.alarmLevel },
      { label: '告警阈值', value: alarmInfo?.alarmThreshold },
      { label: '上报值', value: alarmInfo?.reportedValue },
      { label: '告警时间', value: alarmInfo?.alarmTime },
      { label: '工单描述', value: alarmInfo?.content },
      { label: '附件', value: alarmInfo?.filePath },
    ]
  }

  @Computed get deviceInfo(): DataItem[] {
    if (!this.detailData) {
      return []
    }
    const deviceData = this.detailData.deviceInfo
    return [
      { label: '设备系统', value: deviceData?.categoryName },
      { label: '产品品类', value: deviceData?.subCategoryName },
      { label: '设备名称', value: deviceData?.deviceName },
      { label: '设备编号', value: deviceData?.deviceCode },
      { label: '设备位置', value: deviceData?.deviceLocation },
    ]
  }

  @Computed get handleInfo() {
    if (!this.detailData?.handleDetailList) {
      return []
    }
    return this.detailData.handleDetailList
  }

  onPageShow(): void {
    Store.set('pageEventId', EmitterEventId.ALARM_ORDER_DETAIL)
  }

  aboutToAppear(): void {
    const params = router.getParams() as RouterParams
    this.orderId = params.id
    this.typeCode = params.typeCode
    this.pool = params.pool
    this.getData()
    emitter.on({ eventId: EmitterEventId.ALARM_ORDER_DETAIL }, () => {
      this.getData()
    })
  }
  aboutToDisappear(): void {
    emitter.off(EmitterEventId.ALARM_ORDER_DETAIL)
  }

  private async getData() {
    const res = await getAlarmOrderDetailApi({ id: this.orderId, typeCode: this.typeCode })
    if (res.code === 200) {
      this.detailData = res.data
    }
  }

  @Styles cardStyle() {
    .width('100%')
    .backgroundColor(Color.White)
    .borderRadius(7)
    .padding({ top: 16, bottom: 16, left: 18, right: 18 })
    .shadow({ radius: vp2px(10), offsetX: vp2px(2), offsetY: vp2px(2), color: '#66dbdbdb' })
    .margin({ bottom: 13 })
  }
  build() {
    Column() {
      NavLayout({ title: '告警工单', scrollHeight: 'calc(100% - 24vp)', scrollBackgroundColor: '#f2f4f9' }) {
        Column() {
          Column() {
            Header('发起人信息')
            InnerCard({ data: this.personInfo })
            ButtonToTrack()
          }
          .cardStyle()
          Column() {
            Header('告警信息')
            InnerCard({ data: this.contentInfo })
          }
          .cardStyle()
          Column() {
            Header('关联设备')
            InnerCard({ data: this.deviceInfo })
          }
          .cardStyle()
          if (!!this.handleInfo.length) {
            Column() {
              ForEach(this.handleInfo, (item: HandleDetail, index: number) => {
                Column() {
                  Header(`处理信息${index + 1}`)
                  Column() {
                    Row() {
                      Label('补充说明')
                    }
                    .width('100%')
                    .margin({ bottom: 8 })
                    Row() {
                      Text(item.handleDesc)
                        .fontSize(14)
                        .fontColor('#333333')
                        .lineHeight(20)
                    }
                    .width('100%')
                    Row() {
                      Label('处理图片')
                    }
                    .width('100%')
                    .margin({ top: 20, bottom: 8 })
                    Row() {
                      ForEach(item.handleAttachmentList, (li: HandleAttachment, i: number) => {
                        Image(li.filePath)
                          .width(82)
                          .height(82)
                          .borderRadius(8)
                          .objectFit(ImageFit.Cover)
                          .margin({ left: i > 0 ? 6 : 0 })
                          .onClick(() => {
                            this.photoUris = item.handleAttachmentList.map((item => item.filePath))
                            this.curPhotoIdx = i
                            this.showPhotoViewer = true
                          })
                      }, (_: HandleAttachment, idx: number) => `${idx}`)
                    }
                    .width('100%')
                  }
                  .width('100%')
                  .backgroundColor('#FCFBFE')
                  .borderRadius(7)
                  .margin({ top: 10, bottom: 10 })
                  .padding({ left: 13, right: 13, top: 15, bottom: 15 })
                }
                .margin({ top: index > 0 ? 20 : 0 })
              }, (_: HandleDetail, index: number) => `${index}`)
            }
            .cardStyle()
          }
          if (this.hasButton) {
            ButtonGroup({
              typeCode: this.typeCode,
              businessCode: this.workFlowBusiness?.businessCode,
              orderId: this.orderId,
              pool: this.pool,
              workFlowBusiness: this.workFlowBusiness
            })
              .padding({ right: 6 })
          }
        }
        .width('100%')
        .padding({ top: 14, bottom: 14, left: 12, right: 12 })
      }
      PhotoViewer({
        visible: this.showPhotoViewer,
        photoUris: this.photoUris,
        current: this.curPhotoIdx,
        onClose: () => { this.showPhotoViewer = false }
      })
    }
    .width('100%')
    .height('100%')
    .expandSafeArea()
  }
}