import { BUSINESS_CODE_ENUM } from '../../../constants/workOrder';
import { promptAction, router } from '@kit.ArkUI';
import { WorkFlowBusiness } from '../../../api/types/workOrder';
import { completeTaskApi } from '../../../api/workOrder';
import Modal from '../../../components/Modal';

interface DispatchCompleteParams {
  approveType : number
  operate : string
  onSuccess ?: () => void
}

@ComponentV2
export default struct ButtonGroup {
  @Param typeCode: string = '';
  @Param businessCode: string = '';
  @Param orderId: number = 0;
  @Param pool: boolean = false;
  @Param workFlowBusiness: WorkFlowBusiness | null = null;
  @Local loading: boolean = false;
  @Local dialogId: number = 0;

  @Event onSuccess?: () => void;

  @Computed get isTaskHandler(): boolean {
    return !!this.workFlowBusiness?.taskHandler
  }

  // 处理工单流程
  private async dispatchComplete(params: DispatchCompleteParams) {
    const workFlowBusiness = this.workFlowBusiness
    if (!workFlowBusiness) {
      return
    }
    this.loading = true
    const res = await completeTaskApi({
      approveType: params.approveType,
      operate: params.operate,
      procInstId: workFlowBusiness.procInstId,
      taskId: workFlowBusiness.taskId,
      businessCode: workFlowBusiness.businessCode,
      businessName: workFlowBusiness.businessName,
      businessId: this.orderId,
      nextTaskUserList: [],
      handleDesc: ''
    })
    this.loading = false
    if (res.code === 200) {
      if (params.onSuccess) {
        params.onSuccess()
      } else {
        promptAction.showToast({ message: '操作成功' })
        this.onSuccess?.()
      }
    }
  }

  // 抢单
  private onSnatch() {
    this.dispatchComplete({
      approveType: 1,
      operate: '抢单',
      onSuccess: () => {
        promptAction.showToast({ message: '抢单成功' })
        // this.onSuccess?.()
        setTimeout(() => {
          // 前往我的工单
          // router.pushUrl({ url: '' })
        }, 1000)
      }
    })
  }
  // 转单
  private onForward() {
    console.log('转单')
    router.pushUrl({
      url: 'pages/WorkOrder/repair/Forward',
      params: {
        id: this.orderId,
        procInstId: this.workFlowBusiness?.procInstId,
        taskId: this.workFlowBusiness?.taskId,
        typeCode: this.typeCode
      }
    })
  }
  // 派单
  private onSend() {
    if (this.workFlowBusiness?.choiceNextAssignee === 0) {
      promptAction.openCustomDialog({
        builder: () => { this.SendDialogBuilder() },
        cornerRadius: 12
      }).then((id: number) => {
        this.dialogId = id
      })
    } else {
      router.pushUrl({
        url: 'pages/WorkOrder/repair/Send',
        params: { id: this.orderId }
      })
    }
  }
  @Builder
  SendDialogBuilder() {
    Modal({
      title: '派单',
      message: '派单后将由下一节点流程处理人处理，\n请确认是否通过？',
      onCancel: () => {
        promptAction.closeCustomDialog(this.dialogId)
      },
      onConfirm: () => {
        this.dispatchComplete({
          approveType: 1,
          operate: '派单'
        })
        promptAction.closeCustomDialog(this.dialogId)
      }
    })
  }
  // 完成确认
  private onConfirm() {
    promptAction.openCustomDialog({
      builder: () => { this.ConfirmDialogBuilder() },
      cornerRadius: 12
    }).then((id: number) => {
      this.dialogId = id
    })
  }
  @Builder
  ConfirmDialogBuilder() {
    Modal({
      title: '完成确认',
      message: '您确定需要完成确认吗？',
      onCancel: () => {
        promptAction.closeCustomDialog(this.dialogId)
      },
      onConfirm: () => {
        this.dispatchComplete({
          approveType: 1,
          operate: '完成确认',
        })
        promptAction.closeCustomDialog(this.dialogId)
      }
    })
  }
  // 审核驳回
  private onReject() {
    promptAction.openCustomDialog({
      builder: () => { this.RejectDialogBuilder() },
      cornerRadius: 12
    }).then((id: number) => {
      this.dialogId = id
    })
  }
  @Builder
  RejectDialogBuilder() {
    Modal({
      title: '主管审核',
      message: '您确定需要驳回吗？',
      onCancel: () => {
        promptAction.closeCustomDialog(this.dialogId)
      },
      onConfirm: () => {
        this.dispatchComplete({
          approveType: 4,
          operate: '驳回'
        })
        promptAction.closeCustomDialog(this.dialogId)
      }
    })
  }
  // 审核通过
  private onPass() {
    promptAction.openCustomDialog({
      builder: () => { this.PassDialogBuilder() },
      cornerRadius: 12
    }).then((id: number) => {
      this.dialogId = id
    })
  }
  @Builder
  PassDialogBuilder() {
    Modal({
      title: '主管审核',
      message: '您确定需要通过吗？',
      onCancel: () => {
        promptAction.closeCustomDialog(this.dialogId)
      },
      onConfirm: () => {
        this.dispatchComplete({
          approveType: 1,
          operate: '通过'
        })
        promptAction.closeCustomDialog(this.dialogId)
      }
    })
  }
  // 关闭
  private onClose() {
    promptAction.openCustomDialog({
      builder: () => { this.CloseDialogBuilder() },
      cornerRadius: 12
    }).then((id: number) => {
      this.dialogId = id
    })
  }
  @Builder
  CloseDialogBuilder() {
    Modal({
      title: '关闭工单',
      message: '是否确认关闭工单？关闭后将无法恢复',
      onCancel: () => {
        promptAction.closeCustomDialog(this.dialogId)
      },
      onConfirm: () => {
        this.dispatchComplete({
          approveType: 5,
          operate: '关闭工单'
        })
        promptAction.closeCustomDialog(this.dialogId)
      }
    })
  }

  @Builder PrimaryButton(text: string, onClick?: () => void) {
    Button(text)
      .width(60)
      .height(30)
      .borderRadius(16)
      .backgroundColor('#EF6B4D')
      .fontSize(13)
      .fontColor(Color.White)
      .margin({ left: 6 })
      .onClick(onClick)
  }
  @Builder DefaultButton(text: string, onClick?: () => void) {
    Button(text)
      .width(60)
      .height(30)
      .borderRadius(16)
      .backgroundColor(Color.White)
      .fontSize(13)
      .fontColor('#656565')
      .border({ width: 1, color: '#7a979797', style: BorderStyle.Solid })
      .margin({ left: 6 })
      .onClick(() => { onClick?.() })
  }
  build() {
    Row() {
      Text()
        .width(12)
        .height(12)
        .borderRadius(6)
        .backgroundColor('#f1f2f6')
        .position({ left: -20, top: -6 })
      Text()
        .width(12)
        .height(12)
        .borderRadius(6)
        .backgroundColor('#f1f2f6')
        .position({ right: -20, top: -6 })
      if (this.typeCode === 'GJGD000002') {
        if (this.businessCode === BUSINESS_CODE_ENUM.GD_CLZ) {
          this.PrimaryButton('处理', () => { router.pushUrl(({ url: 'pages/WorkOrder/alarm/Handle', params: { id: this.orderId, typeCode: this.typeCode } })) })
          this.PrimaryButton('转单', () => { this.onForward() })
        } else if (this.businessCode === BUSINESS_CODE_ENUM.GD_ZGCL) {
          this.PrimaryButton('驳回', () => { this.onReject() })
          this.PrimaryButton('通过', () => { this.onPass() })
        }
      } else {
        if (this.pool && this.businessCode === BUSINESS_CODE_ENUM.GD_DJD && this.workFlowBusiness?.grabMode === 1) {
          this.PrimaryButton('抢单', () => { this.onSnatch() })
        }
        if (this.isTaskHandler) {
          this.PrimaryButton('转单', () => { this.onForward() })
        }
        if (this.isTaskHandler) {
          if (this.businessCode === BUSINESS_CODE_ENUM.GD_DJD) {
            this.PrimaryButton('派单', () => { this.onSend() })
          } else if (this.businessCode === BUSINESS_CODE_ENUM.GD_SMLX) {
            this.PrimaryButton('确定', () => { router.pushUrl({ url: 'pages/WorkOrder/repair/Receive', params: { id: this.orderId } }) })
          }else if (this.businessCode === BUSINESS_CODE_ENUM.GD_WXCL) {
            this.PrimaryButton('通过', () => { router.pushUrl({ url: 'pages/WorkOrder/repair/Handle', params: { id: this.orderId } }) })
          } else if (this.businessCode === BUSINESS_CODE_ENUM.GD_WCQR) {
            this.PrimaryButton('完成', () => { this.onConfirm() })
          } else if (this.businessCode === BUSINESS_CODE_ENUM.GD_ZGCL) {
            this.PrimaryButton('驳回', () => { this.onReject() })
            this.PrimaryButton('通过', () => { this.onPass() })
          }
        }
        if (!!this.workFlowBusiness?.closed) {
          this.DefaultButton('关闭', () => { this.onClose() })
        }
      }
    }
    .width('100%')
    .height(50)
    .border({ width: { top: 1 }, color: '#24979797', style: BorderStyle.Dashed })
    .justifyContent(FlexAlign.End)
  }
}