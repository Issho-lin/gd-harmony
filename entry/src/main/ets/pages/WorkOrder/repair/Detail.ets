import NavLayout from '../../../layouts/NavLayout'
import { router } from '@kit.ArkUI'
import { getRepairOrderDetailApi } from '../../../api/workOrder'
import { BUSINESS_CODE_ENUM, WORK_LEVEL_MAP } from '../../../constants/workOrder';
import {
  RepairPerson,
  RepairRecordList,
  RepairType,
  ResRepairOrderDetail,
  WorkFlowBusiness,
  WorkOrderFile
} from '../../../api/types/workOrder';
import { PhotoViewer } from '../../../components';
import ButtonGroup from '../components/ButtonGroup';
import Store from '../../../store';
import { EmitterEventId } from '../../../constants/events';
import { emitter } from '@kit.BasicServicesKit';
import { ButtonToTrack, Header, InnerCard, Label, Value } from '../components/DetailBuilder';

interface RouterParams { id: number, typeCode: string, pool: boolean }
interface DataItem { label: string, value: string }
interface ImageFile { id: number, fileName: string, filePath: string }

@Entry
@ComponentV2
struct RepairOrderDetail {
  @Local orderId: number = 0;
  @Local typeCode: string = '';
  @Local detailData: ResRepairOrderDetail | null = null;
  @Local showPhotoViewer: boolean = false;
  @Local curPhotoIdx: number = 0;
  @Local photoUris: string[] = [];
  @Local pool: boolean = false;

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

  @Computed get orderInfo(): DataItem[] {
    if (!this.detailData) {
      return []
    }
    const data = this.detailData.repairDetailsInfoVO
    return [
      { label: '工单编号', value: data?.workCode },
      { label: '申请人', value: data?.initiatorName },
      { label: '联系电话', value: data?.initiatorMobile },
      { label: '提交时间', value: data?.createTime }
    ]
  }

  @Computed get contentInfo(): DataItem[] {
    if (!this.detailData) {
      return []
    }
    const data = this.detailData.repairContentVO
    return [
      { label: '维修类型', value: data?.repairTypeName },
      { label: '维修说明', value: data?.repairDes },
      { label: '维修地点', value: data?.repairAddress },
      { label: '维修等级', value: data?.workLevel ? WORK_LEVEL_MAP.get(`${data.workLevel}`) ?? '--' : '--' },
    ]
  }

  @Computed get imageFiles(): ImageFile[] {
    if (!this.detailData?.repairContentVO?.repairFile) {
      return []
    }
    const IMAGES_TYPE = new Set(['png', 'jpg', 'jpeg']);
    return this.detailData.repairContentVO.repairFile.filter((item) => {
      const arr = item.fileName.split('.')
      const suffix = arr[arr.length - 1]
      return IMAGES_TYPE.has(suffix)
    }).map<ImageFile>(item => ({
      id: item.id,
      fileName: item.fileName,
      filePath: item.filePath
    }))
  }

  @Computed get repairRecordList() {
    if (!this.detailData?.repairRecordList) {
      return []
    }
    return this.detailData.repairRecordList
  }

  onPageShow(): void {
    Store.set('pageEventId', EmitterEventId.REPAIR_ORDER_DETAIL)
  }

  aboutToAppear(): void {
    const params = router.getParams() as RouterParams
    this.orderId = params.id
    this.typeCode = params.typeCode
    this.pool = params.pool
    this.getData()
    emitter.on({ eventId: EmitterEventId.REPAIR_ORDER_DETAIL }, () => {
      this.getData()
    })
  }
  aboutToDisappear(): void {
    emitter.off(EmitterEventId.REPAIR_ORDER_DETAIL)
  }

  private async getData() {
    const res = await getRepairOrderDetailApi({ id: this.orderId })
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
      NavLayout({ title: '维修工单', scrollHeight: 'calc(100% - 24vp)', scrollBackgroundColor: '#f2f4f9', onRefreshing: (): Promise<void> => this.getData() }) {
        Column() {
          Column() {
            Header('工单信息')
            InnerCard({ data: this.orderInfo })
            ButtonToTrack()
          }
          .cardStyle()
          Column() {
            Header('具体内容')
            InnerCard({ data: this.contentInfo })
          }
          .cardStyle()
          if (!!this.imageFiles.length) {
            Column() {
              Header('提单附件')
              Row() {
                ForEach(this.imageFiles, (item: ImageFile, index: number) => {
                  Image(item.filePath)
                    .width(82)
                    .height(82)
                    .borderRadius(8)
                    .objectFit(ImageFit.Cover)
                    .margin({ left: index > 0 ? 6 : 0 })
                    .onClick(() => {
                      this.photoUris = this.imageFiles.map(item => item.filePath)
                      this.curPhotoIdx = index
                      this.showPhotoViewer = true
                    })
                }, (item: ImageFile) => `${item.id}`)
              }
              .width('100%')
            }
            .cardStyle()
          }
          if (!!this.repairRecordList.length) {
            Column() {
              ForEach(this.repairRecordList, (item: RepairRecordList, index: number) => {
                Column() {
                  Header(`维修信息${index + 1}`)
                  Column() {
                    ForEach(item.repairTypeList, (li: RepairType, i: number) => {
                      Column() {
                        Row() {
                          Label('维修类型')
                          Value(li.name)
                        }
                        .width('100%')
                        .height(30)
                        .justifyContent(FlexAlign.SpaceBetween)
                        Row() {
                          Label('参考工时')
                          Value(li.showManHour)
                        }
                        .width('100%')
                        .height(30)
                        .justifyContent(FlexAlign.SpaceBetween)
                      }
                      .border({ width: { top: i > 0 ? 1 : 0 }, color: '#F1F1F1' })
                      .padding({ top: i > 0 ? 10 : 0, bottom: i < item.repairTypeList.length - 1 || item.repairPersonList.length > 0 ? 10 : 0 })
                    })
                    ForEach(item.repairPersonList, (li: RepairPerson, i: number) => {
                      Column() {
                        Row() {
                          Label('维修人员')
                          Value(li.repairStaffName)
                        }
                        .width('100%')
                        .height(30)
                        .justifyContent(FlexAlign.SpaceBetween)
                        Row() {
                          Label('参考工时')
                          Value(li.showManHour)
                        }
                        .width('100%')
                        .height(30)
                        .justifyContent(FlexAlign.SpaceBetween)
                      }
                      .border({ width: { top: i > 0 || item.repairTypeList.length > 0 ? 1 : 0 }, color: '#F1F1F1' })
                      .padding({ top: i > 0  || item.repairTypeList.length > 0 ? 10 : 0, bottom: i < item.repairTypeList.length - 1 ? 10 : 0 })
                    })
                  }
                  .width('100%')
                  .backgroundColor('#FCFBFE')
                  .borderRadius(7)
                  .margin({ top: 10, bottom: 10 })
                  .padding({ left: 13, right: 13, top: 15, bottom: 15 })
                  Header('补充说明')
                  Column() {
                    Row() {
                      Label('备注')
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
                      ForEach(item.workOrderFileList, (li: WorkOrderFile, i: number) => {
                        Image(li.filePath)
                          .width(82)
                          .height(82)
                          .borderRadius(8)
                          .objectFit(ImageFit.Cover)
                          .margin({ left: i > 0 ? 6 : 0 })
                          .onClick(() => {
                            this.photoUris = item.workOrderFileList.map((item => item.filePath))
                            this.curPhotoIdx = i
                            this.showPhotoViewer = true
                          })
                      }, (item: WorkOrderFile) => `${item.id}`)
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
              }, (_: RepairRecordList, index: number) => `${index}`)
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