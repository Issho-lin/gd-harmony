import NavLayout from '../../../layouts/NavLayout'
import { Card, GradientButton, PhotoPicker } from '../../../components'
import { promptAction, router } from '@kit.ArkUI';
import { completeTaskApi, getAlarmOrderDetailApi } from '../../../api/workOrder';
import { WorkFlowBusiness } from '../../../api/types/workOrder';
import { uploadFile } from '../../../server/interceptor';
import { AssetUploadUrl } from '../../../api/upload';
import { emitter } from '@kit.BasicServicesKit';
import Store from '../../../store';

interface RouterParams { id: number, typeCode: string }

@Entry
@ComponentV2
struct AlarmWorkOrderHandle {
  @Local photoUris: string[] = [];
  @Local handleDesc: string = '';
  @Local loading: boolean = false;
  @Local orderId: number = -1;
  @Local workFlowBusiness: WorkFlowBusiness | null = null;

  onPageShow(): void {
    const params = router.getParams() as RouterParams
    this.orderId = params.id
    getAlarmOrderDetailApi({ id: params.id, typeCode: params.typeCode }).then(res => {
      if (res.code === 200) {
        this.workFlowBusiness = res.data?.workFlowBusiness
      }
    })
  }

  private async onSubmit() {
    if (!this.workFlowBusiness) {
      return
    }
    this.loading = true
    const attachmentList = await uploadFile(getContext(this), {
      url: AssetUploadUrl,
      fileUris: this.photoUris,
    })
    const res = await completeTaskApi({
      approveType: 1,
      operate: '处理',
      nextTaskUserList: [],
      procInstId: this.workFlowBusiness.procInstId,
      taskId: this.workFlowBusiness.taskId,
      businessId: this.orderId,
      businessCode: this.workFlowBusiness.businessCode,
      businessName: this.workFlowBusiness.businessName,
      handleDesc: this.handleDesc,
      handleAttachmentList: attachmentList
    })
    if (res.code === 200) {
      const pageEventId = Store.get('pageEventId') as number
      promptAction.showToast({ message: '操作成功' })
      router.back()
      emitter.emit({ eventId: pageEventId })
    }
  }

  build() {
    Column() {
      NavLayout({ title: '告警处理' }) {
        Column() {
          Card() {
            Column() {
              Row() {
                Text('处理工单')
                  .fontColor('#333333')
                  .fontSize(14)
                  .fontWeight(600)
                  .margin({ left: 6, bottom: 6 })
              }
              .width('100%')
              .height(40)
              .justifyContent(FlexAlign.Start)
              TextArea({ placeholder: '请填写备注', text: $$this.handleDesc })
                .placeholderFont({ size: 14 })
                .placeholderColor('#4d333333')
                .borderRadius(8)
                .height(120)
                .fontSize(14)
                .maxLength(200)
                .showCounter(true)
            }
          }
          Card() {
            Column() {
              Row() {
                Text('上传图片')
                  .fontColor('#333333')
                  .fontSize(14)
                  .fontWeight(600)
                  .margin({ left: 6, bottom: 6 })
              }
              .width('100%')
              .height(40)
              .justifyContent(FlexAlign.Start)
              Row() {
                PhotoPicker({ maxCount: 5, value: this.photoUris, onChange: (uris: string[]) => { this.photoUris = uris } })
              }
              .width('100%')
            }
          }
          GradientButton({
            text: '确定',
            loading: this.loading,
            onclick: () => { this.onSubmit() }
          })
            .width(300)
            .margin({ top: 40 })
        }
        .backgroundColor('#F3F5FA')
        .width('100%')
        .height('100%')
        .padding({ left: 16, right: 16, top: 20 })
      }
    }
    .width('100%')
    .height('100%')
    .expandSafeArea()
  }
}