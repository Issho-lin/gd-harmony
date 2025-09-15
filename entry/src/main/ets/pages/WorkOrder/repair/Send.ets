import { completeTaskApi, getEmployeeUserByIdApi, getRepairOrderDetailApi } from '../../../api/workOrder';
import { Loading, Selector } from '../../../components'
import NavLayout from '../../../layouts/NavLayout'
import Store from '../../../store';
import { promptAction, router } from '@kit.ArkUI';
import { WorkFlowBusiness } from '../../../api/types/workOrder';
import { emitter } from '@kit.BasicServicesKit';

interface Option { label: string, value: number | string }
interface RouterParams { id: number }

@Entry
@ComponentV2
struct RepairOrderSend {
  @Local loading: boolean = false;
  @Local userList: Option[] = [];
  @Local checkedUserValue?: number = undefined;
  @Local checkedUserLabel: string = '';
  @Local orderId: number = -1;
  @Local workFlowBusiness: WorkFlowBusiness | null = null;

  onPageShow(): void {
    const params = router.getParams() as RouterParams
    this.orderId = params.id
    getRepairOrderDetailApi({ id: params.id }).then(res => {
      if (res.code === 200) {
        this.workFlowBusiness = res.data?.workFlowBusiness
      }
    })
  }

  private async onOpenUserList() {
    const projectId = Store.get('projectId')
    const rst = await getEmployeeUserByIdApi({ projectId })
    if (rst.code === 200) {
      this.userList = rst.data.map<Option>(item => ({
        label: item.userName,
        value: item.userId,
      }))
    }
  }

  private onChangeUser(v: number, label: string) {
    this.checkedUserValue = v
    this.checkedUserLabel = label
  }

  private async onSubmit() {
    if (!this.checkedUserValue) {
      promptAction.showToast({ message: '请选择接单人员' })
      return
    }
    if (!this.workFlowBusiness) {
      return
    }
    this.loading = true
    const res = await completeTaskApi({
      approveType: 1,
      operate: '派单',
      nextTaskUserList: [{
        userId: this.checkedUserValue,
        userName: this.checkedUserLabel,
        userType: 0
      }],
      procInstId: this.workFlowBusiness.procInstId,
      taskId: this.workFlowBusiness.taskId,
      businessId: this.orderId,
      businessCode: this.workFlowBusiness.businessCode,
      businessName: this.workFlowBusiness.businessName,
      handleDesc: ''
    })
    this.loading = false
    if (res.code === 200) {
      const pageEventId = Store.get('pageEventId') as number
      promptAction.showToast({ message: '派单成功' })
      router.back()
      emitter.emit({ eventId: pageEventId })
    }
  }

  build() {
    Column() {
      NavLayout({ title: '派单' }) {
        Column() {
          Row() {
            Row() {
              Text('*')
                .fontColor(Color.Red)
              Text('与客户联系上门')
                .fontColor('#333333')
                .fontSize(14)
                .margin({ left: 6 })
            }
            Row() {
              Selector({
                options: this.userList,
                mode: 'simple',
                arrowIcon: '\ue687',
                arrowSize: 14,
                arrowColor: '#80333333',
                onOpen: () => { this.onOpenUserList() },
                value: this.checkedUserValue,
                onChange: (v, label) => { this.onChangeUser(v as number, label as string) }
              })
            }
            .justifyContent(FlexAlign.End)
            .layoutWeight(1)
          }
          .padding({ left: 16, right: 16 })
          .justifyContent(FlexAlign.SpaceBetween)
          .height(42)
          .width('100%')
          .backgroundColor(Color.White)
          .borderRadius(8)
          .shadow({
            offsetX: 2,
            offsetY: 2,
            radius: 7,
            color: 'rgba(0, 0, 0, 0.03)',
            type: ShadowType.BLUR,
          })
          Row() {
            Button({ stateEffect: !this.loading }) {
              Row() {
                if (this.loading) {
                  Loading()
                }
                Text('确定')
                  .fontSize(14)
                  .fontWeight(600)
                  .fontColor(Color.White)
              }
            }
            .width(300)
            .height(42)
            .fontSize(14)
            .linearGradient({ angle: 168, colors: [['#F6A391', 0], ['#ED6444', 1]], direction: GradientDirection.Right })
            .onClick(() => { this.onSubmit() })
          }
          .justifyContent(FlexAlign.Center)
          .alignItems(VerticalAlign.Center)
          .width('100%')
          .height(66)
          .margin({ top: 40 })
        }
        .backgroundColor('#F3F5FA')
        .height('100%')
        .padding({ left: 16, right: 16, top: 20 })
      }
    }
    .width('100%')
    .height('100%')
    .expandSafeArea()
  }
}