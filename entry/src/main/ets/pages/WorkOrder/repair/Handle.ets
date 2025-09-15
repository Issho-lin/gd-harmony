import NavLayout from '../../../layouts/NavLayout'
import { Card, TreeSelector, Selector, PhotoPicker, Loading } from '../../../components'
import { promptAction, router } from '@kit.ArkUI';
import {
  getRepairOrderHandleListApi,
  getRepairTypeListApi,
  getRepairOrderDetailApi,
  repairOrderHandleApi
} from '../../../api/workOrder';
import { ResRepairTypeList, WorkFlowBusiness, RepairTypeList, RepairPersonList } from '../../../api/types/workOrder';
import { TreeNodeBean } from '../../../components/Tree';
import { getEmployeeUserByIdApi } from '../../../api/common';
import Store from '../../../store';
import { uploadFile } from '../../../server/interceptor';
import { emitter } from '@kit.BasicServicesKit';
import { AssetUploadUrl } from '../../../api/upload';

interface HeaderProps { text: string, required?: boolean }
interface DataItem { label1: string, value1: string, label2: string, value2: string, id: number }
interface InnerCardProps { data: DataItem[], editable?: boolean, onChange?: (v: string, id: number) => void }
interface RouterParams { id: number }
interface AddButtonProps { label: string, placeholder?: string, open: () => void }
interface Option<T> { label: string, value: number | string, extra: T }
interface UserMap { id: number, label: string, hour: string }

@Entry
@ComponentV2
struct RepairOrderHandle {
  @Local orderId: number = 0;
  @Local checkedTypeList: DataItem[] = [];
  @Local checkedUserList: DataItem[] = [];
  @Local showTypeList: boolean = false;
  @Local typeTree: TreeNodeBean[] = [];
  @Local userList: Option<string>[] = [];
  @Local handleDesc: string = '';
  @Local photoUris: string[] = [];
  @Local workFlowBusiness: WorkFlowBusiness | null = null;
  @Local loading: boolean = false;

  @Computed get checkedTypeValue() {
    return this.checkedTypeList.map(item => `${item.id}`)
  }
  @Computed get checkedUserValue() {
    return this.checkedUserList.map(item => item.id)
  }
  @Computed get totalTypeHour() {
    return this.checkedTypeList.reduce((a, b) => a + Number(b.value2), 0)
  }
  @Computed get totalUserHour() {
    return this.checkedUserList.reduce((a, b) => a + Number(b.value2), 0)
  }

  onPageShow(): void {
    const params = router.getParams() as RouterParams
    this.orderId = params.id
    getRepairOrderHandleListApi({ id: params.id }).then(res => {
      if (res.code === 200) {
        this.checkedTypeList = res.data?.workRepairCheckVO?.repairTypeList?.map<DataItem>(item => ({
          id: item.id,
          label1: '维修类型',
          value1: item.name,
          label2: '参考工时',
          value2: `${item.manHour ?? ''}`
        })) ?? []
        this.checkedUserList = res.data?.workRepairCheckStaffRecordsVO?.repairPersonList?.map<DataItem>(item => ({
          id: item.repairStaffId,
          label1: '维修人员',
          value1: item.repairStaffName,
          label2: '工时',
          value2: `${item.manHour ?? ''}`
        })) ?? []
      }
    })

    getRepairOrderDetailApi({ id: params.id }).then(res => {
      if (res.code === 200) {
        this.workFlowBusiness = res.data?.workFlowBusiness
      }
    })
  }

  private async onOpenRepairType() {
    const res = await getRepairTypeListApi()
    if (res.code === 200) {
      this.typeTree = this.generateTreeData(res.data, '-1', 1)
    }
  }

  private async onOpenUserList() {
    const projectId = Store.get('projectId')
    const res = await getEmployeeUserByIdApi({ projectId })
    if (res.code === 200) {
      this.userList = res.data.map<Option<string>>(item => ({
        label: item.userName,
        value: item.userId,
        extra: ''
      }))
    }
  }

  private onChangeUserHour(v: string, id: number) {
    this.checkedUserList = this.checkedUserList.map((item) => {
      if (item.id === id) {
        item.value2 = v
      }
      return item
    })
  }

  private generateTreeData(data: ResRepairTypeList[], pid: string, level: number) {
    return data.map(item => {
      const tNode = new TreeNodeBean(pid, `${item.id}`, item.name, level, item)
      if (item.childTree?.length) {
        tNode.child = this.generateTreeData(item.childTree, `${item.id}`, level + 1)
      }
      return tNode
    })
  }

  private onChangeRepairType(_v: string[], items: TreeNodeBean<ResRepairTypeList>[]) {
    this.checkedTypeList = items.map<DataItem>(item => ({
      id: Number(item.id),
      label1: '维修类型',
      value1: item.name,
      label2: '参考工时',
      value2: `${item.extra?.manHour ?? ''}`
    }))
  }

  private onDeleteRepairType(item: DataItem) {
    this.checkedTypeList = this.checkedTypeList.filter(li => li.id !== item.id)
  }

  private onChangeUser(v: number[]) {
    const userMap: Map<number, UserMap> = new Map()
    this.userList.forEach(item => {
      userMap.set(item.value as number, { id: item.value as number, label: item.label, hour: '' })
    })
    this.checkedUserList.forEach(item => {
      if (item.value2) {
        userMap.set(item.id, { id: item.id, label: item.label1, hour: item.value2 })
      }
    })
    this.checkedUserList = v.map<DataItem>((k) => {
      const cur = userMap.get(k) as UserMap
      return {
        id: cur.id,
        label1: '维修人员',
        value1: cur.label,
        label2: '工时',
        value2: cur.hour
      }
    })
  }

  private onDeleteUser(item: DataItem) {
    this.checkedUserList = this.checkedUserList.filter(li => li.id !== item.id)
  }

  private async onSubmit() {
    if (!this.checkedTypeList.length) {
      promptAction.showToast({ message: '请选择维修类型' })
      return
    }
    if (!this.checkedUserList.length) {
      promptAction.showToast({ message: '请选择维修人员' })
      return
    }
    if (this.checkedUserList.some(item => !item.value2)) {
      promptAction.showToast({ message: '请填写维修人员工时' })
      return
    }
    if (!this.workFlowBusiness) {
      return
    }
    this.loading = true
    const attachmentList = await uploadFile(getContext(this), {
      url: AssetUploadUrl,
      fileUris: this.photoUris,
    })
    const res = await repairOrderHandleApi({
      id: this.orderId,
      repairTypeList: this.checkedTypeList.map<RepairTypeList>(item => ({
        id: item.id,
        name: item.value1
      })),
      repairPersonList: this.checkedUserList.map<RepairPersonList>(item => ({
        repairStaffId: item.id,
        repairStaffName: item.value1,
        manHour: Number(item.value2 ?? 0)
      })),
      handleDesc: this.handleDesc,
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
    this.loading = false
    if (res.code === 200) {
      const pageEventId = Store.get('pageEventId') as number
      promptAction.showToast({ message: '操作成功' })
      router.back()
      emitter.emit({ eventId: pageEventId })
    }
  }
  @Builder Header($$: HeaderProps) {
    Row() {
      if ($$.required) {
        Text('*')
          .fontColor('#f00')
          .margin({ right: 6 })
      }
      Text($$.text)
        .fontColor('#333333')
        .fontWeight(600)
        .lineHeight(22)
        .fontSize(16)
    }
  }
  @Builder SwipeAction(item: DataItem, name: string) {
    Button('删除')
      .type(ButtonType.Normal)
      .role(ButtonRole.ERROR)
      .borderRadius(0)
      .fontSize(14)
      .fontColor(Color.White)
      .width(80)
      .height('100%')
      .onClick(() => {
        if (name === 'type') {
          this.onDeleteRepairType(item)
        } else {
          this.onDeleteUser(item)
        }
      })
  }
  @Builder InnerCard(props: InnerCardProps) {
    List() {
      ForEach(props.data, (item: DataItem) => {
        ListItem() {
          Column() {
            Row() {
              Text(item.label1)
                .fontSize(14)
                .fontColor('#AEAEAE')
              Text(item.value1)
                .fontSize(14)
                .fontColor('#333333')
            }
            .width('100%')
            .height(30)
            .justifyContent(FlexAlign.SpaceBetween)
            Row() {
              Text(item.label2)
                .fontSize(14)
                .fontColor('#AEAEAE')
              if (props.editable) {
                Row() {
                  TextInput({ text: item.value2 })
                    .width(70)
                    .height(30)
                    .type(InputType.Number)
                    .fontSize(14)
                    .borderRadius(6)
                    .margin({ right: 6 })
                    .onChange((v: string) => { props.onChange?.(v, item.id) })
                  Text('分钟')
                    .fontSize(14)
                    .fontColor('#333333')
                }
              } else {
                Text(`${item.value2}分钟`)
                  .fontSize(14)
                  .fontColor('#333333')
              }
            }
            .width('100%')
            .height(36)
            .justifyContent(FlexAlign.SpaceBetween)
          }
          .margin({ top: 10, bottom: 10 })
          .padding({ left: 14, right: 14 })
        }
        .swipeAction({
          end: {
            builder: () => { this.SwipeAction(item, props.editable ? 'user' : 'type') },
            actionAreaDistance: 0
          },
          edgeEffect: SwipeEdgeEffect.None
        })
      }, (item: DataItem) => `${item.id}`)
    }
    .listDirection(Axis.Vertical)
    .width('100%')
    .height('auto')
    .backgroundColor('#FCFBFE')
    .borderRadius(7)
    .margin({ top: 10 })
    .divider({ strokeWidth: 1, startMargin: 0, endMargin: 0, color: '#F1F1F1' })
  }
  @Builder AddButton($$: AddButtonProps) {
    Row() {
      Button() {
        Row() {
          Image($r('app.media.ic_add'))
            .width(13)
            .height(13)
            .margin({ right: 6 })
          Text('添加')
            .fontColor('#EF6F48')
            .fontSize(13)
        }
      }
      .type(ButtonType.Normal)
      .width(184)
      .height(36)
      .border({ width: 1, style: BorderStyle.Dashed, color: '#FDB07E', radius: 6 })
      .backgroundColor('#FFF5EF')
      .margin({ top: 20, bottom: 10 })
      .onClick(() => {
        $$.open()
      })
    }
    .width('100%')
    .justifyContent(FlexAlign.Center)
  }
  build() {
    Column() {
      Row() {
        NavLayout({ title: '维修处理' }) {
          Column() {
            Card() {
              Row() {
                this.Header({ text: '维修类型', required: true })
                Row() {
                  Text('维修用时：')
                    .fontSize(14)
                    .fontColor('#333333')
                  Text(`${this.totalTypeHour}分钟`)
                    .fontSize(14)
                    .fontColor('#EE6C4E')
                }
              }
              .width('100%')
              .justifyContent(FlexAlign.SpaceBetween)
              this.InnerCard({ data: this.checkedTypeList })
              TreeSelector({
                data: this.typeTree,
                customStyle: true,
                children: this.AddButton,
                onOpen: async () => { await this.onOpenRepairType() },
                value: this.checkedTypeValue,
                onChange: (v, items) => { this.onChangeRepairType(v as string[], items as TreeNodeBean<ResRepairTypeList>[]) }
              })
            }
            Card() {
              Row() {
                this.Header({ text: '维修人员', required: true })
                Row() {
                  Text('实际总工时：')
                    .fontSize(14)
                    .fontColor('#333333')
                  Text(`${this.totalUserHour}分钟`)
                    .fontSize(14)
                    .fontColor('#EE6C4E')
                }
              }
              .width('100%')
              .justifyContent(FlexAlign.SpaceBetween)
              this.InnerCard({ data: this.checkedUserList, editable: true, onChange: (v: string, id: number): void => { this.onChangeUserHour(v, id) } })
              Selector({
                options: this.userList,
                customStyle: true,
                children: this.AddButton,
                mode: 'multiple',
                onOpen: () => { this.onOpenUserList() },
                value: this.checkedUserValue,
                onChange: (v) => { this.onChangeUser(v as number[]) }
              })
                .width('100%')
                .height(66)
            }
            Card() {
              Row() {
                this.Header({ text: '补充说明' })
              }
              .width('100%')
              TextArea({ placeholder: '请输入备注，200字以内', text: $$this.handleDesc })
                .height(160)
                .borderRadius(4)
                .margin({ top: 10 })
                .fontSize(14)
                .placeholderColor('#bcbcbc')
                .placeholderFont({ size: 14 })
                .maxLength(200)
                .showCounter(true)
            }
            Card() {
              Row() {
                this.Header({ text: '处理图片' })
              }
              .width('100%')
              Row() {
                PhotoPicker({ maxCount: 6, value: this.photoUris, onChange: (uris: string[]) => { this.photoUris = uris } })
              }
              .width('100%')
              .margin({ top: 10 })
            }
          }
          .width('100%')
          .padding({ top: 14, bottom: 14, left: 12, right: 12 })
          .backgroundColor('#f2f4f9')
        }
      }
      .width('100%')
      .layoutWeight(1)
      .expandSafeArea()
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
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Start)
    .expandSafeArea()
  }
}