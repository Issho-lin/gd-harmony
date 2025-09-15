import { WorkFlowBusiness } from '../../../api/types/workOrder'
import { AssetUploadUrl } from '../../../api/upload'
import { Card, GradientButton, PhotoPicker, RadioGroup } from '../../../components'
import { RadioOptions } from '../../../components/RadioGroup'
import NavLayout from '../../../layouts/NavLayout'
import { uploadFile } from '../../../server/interceptor'
import { promptAction, router } from '@kit.ArkUI'
import { contactCustomerApi, getRepairOrderDetailApi } from '../../../api/workOrder'
import { emitter } from '@kit.BasicServicesKit'
import Store from '../../../store'

const ConfirmMethodOptions: RadioOptions[] = [
  { label: '上门确认', value: '1' },
  { label: '电话确认', value: '2' }
]

interface RouterParams { id: number }

@Entry
@ComponentV2
struct RepairOrderReceive {
  @Local checkFlag: string = '1';
  @Local photoUris: string[] = [];
  @Local loading: boolean = false;
  @Local orderId: number = -1;
  @Local workFlowBusiness: WorkFlowBusiness | null = null;
  @Local handleDesc: string = '';

  onPageShow(): void {
    const params = router.getParams() as RouterParams
    this.orderId = params.id
    getRepairOrderDetailApi({ id: params.id }).then(res => {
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
    const res = await contactCustomerApi({
      id: this.orderId,
      checkFlag: Number(this.checkFlag),
      attachmentList,
      taskParam: {
        procInstId: this.workFlowBusiness.procInstId,
        taskId: this.workFlowBusiness.taskId,
        approveType: 1,
        businessId: this.orderId,
        businessCode: this.workFlowBusiness.businessCode,
        businessName: this.workFlowBusiness.businessName,
        operate: '通过',
        handleDesc: this.handleDesc,
        nextTaskUserList: []
      }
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
      NavLayout({ title: '与客户联系上门' }) {
        Column() {
          Card() {
            Row() {
              Row() {
                Text('*')
                  .fontColor(Color.Red)
                Text('确认方式')
                  .fontColor('#333333')
                  .fontSize(14)
                  .margin({ left: 6 })
              }
              Row() {
                RadioGroup({
                  options: ConfirmMethodOptions,
                  group: 'confirmMethod',
                  value: this.checkFlag,
                  onChange: (v: string) => { this.checkFlag = v }
                })
              }
              .layoutWeight(1)
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceBetween)
            Column() {
              Row() {
                Text('确认说明')
                  .fontColor('#333333')
                  .fontSize(14)
                  .margin({ left: 6 })
              }
              .width('100%')
              .height(40)
              .margin({ top: 10 })
              .justifyContent(FlexAlign.Start)
              TextArea({ placeholder: '请填写备注', text: $$this.handleDesc })
                .placeholderFont({ size: 14 })
                .placeholderColor('#4d333333')
                .borderRadius(8)
                .height(120)
                .fontSize(14)
                .maxLength(200)
                .showCounter(true)
              Row() {
                Text('确认图片')
                  .fontColor('#333333')
                  .fontSize(14)
                  .margin({ left: 6 })
              }
              .width('100%')
              .height(40)
              .margin({ top: 10 })
              .justifyContent(FlexAlign.Start)
              Row() {
                PhotoPicker({ maxCount: 3, value: this.photoUris, onChange: (uris: string[]) => { this.photoUris = uris } })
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