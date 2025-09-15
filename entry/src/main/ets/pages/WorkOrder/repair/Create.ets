import { getBuildingListApi } from '../../../api/common';
import { ResRepairTypeList } from '../../../api/types/workOrder';
import { AssetUploadUrl } from '../../../api/upload';
import { createRepairOrderApi, getRepairTypeListApi } from '../../../api/workOrder';
import { GradientButton, PhotoPicker, Picker, Selector, TreeSelector } from '../../../components'
import { TreeNodeBean } from '../../../components/Tree';
import { ORDER_SOURCE_MAP, WORK_LEVEL_MAP } from '../../../constants/workOrder';
import NavLayout from '../../../layouts/NavLayout'
import { uploadFile } from '../../../server/interceptor';
import Store from '../../../store';
import { generateMapToOptions } from '../../../utils/tool';
import { Header, Label } from '../components/DetailBuilder'
import { promptAction, router } from '@kit.ArkUI';

interface Option  { label : string, value : number | string }

@Entry
@ComponentV2
struct CreateRepairOrder {
  @Local sourceOptions: Option[] = [];
  @Local buildingList: Option[] = [];
  @Local photoUris: string[] = [];
  @Local typeTree: TreeNodeBean[] = [];
  @Local levelOptions: Option[] = [];
  @Local orderSource?: number = undefined;
  @Local buildingId?: number = undefined;
  @Local buildingName: string = '';
  @Local checkedRepairType: Option[] = [];
  @Local workLevel?: number = undefined;
  @Local addressDetail: string = '';
  @Local content: string = '';
  @Local loading: boolean = false;

  @Computed get repairTypeValue() {
    return this.checkedRepairType.map(item => `${item.value}`)
  }

  private async onOpenBuilding() {
    const projectId = Store.get('projectId')
    const res = await getBuildingListApi({ projectId })
    if (res.code === 200) {
      this.buildingList = res.data.map<Option>(item => ({ label: item.name, value: item.id }))
    }
  }

  private generateTreeData(data: ResRepairTypeList[], pid: string, level: number) {
    return data.map(item => {
      const tNode = new TreeNodeBean(pid, `${item.id}`, item.name, level, item, false, !item.isOpen)
      if (item.childTree?.length) {
        tNode.child = this.generateTreeData(item.childTree, `${item.id}`, level + 1)
      }
      return tNode
    })
  }

  private async onOpenRepairType() {
    const res = await getRepairTypeListApi()
    if (res.code === 200) {
      this.typeTree = this.generateTreeData(res.data, '-1', 1)
    }
  }
  private onChangeRepairType(_v: string[], items: TreeNodeBean<ResRepairTypeList>[]) {
    console.log('repairType', JSON.stringify(items))
    this.checkedRepairType = items.map<Option>(item => ({
      label: item.name,
      value: Number(item.id)
    }))
  }

  private async onSubmit() {
    if (!this.orderSource) {
      promptAction.showToast({ message: '请选择起单来源' })
      return
    }
    if (!this.buildingName) {
      promptAction.showToast({ message: '请选择报修楼栋' })
      return
    }
    if (!this.addressDetail) {
      promptAction.showToast({ message: '请填写详细地址' })
      return
    }
    if (!this.checkedRepairType.length) {
      promptAction.showToast({ message: '请选择维修种类' })
      return
    }
    if (!this.workLevel) {
      promptAction.showToast({ message: '请选择维修等级' })
      return
    }
    if (!this.content) {
      promptAction.showToast({ message: '请填写报修内容' })
      return
    }
    this.loading = true
    const attachmentList = await uploadFile(getContext(this), {
      url: AssetUploadUrl,
      fileUris: this.photoUris,
    })
    const projectId = Store.get('projectId')
    const projectName = Store.get('projectName')
    const res = await createRepairOrderApi({
      projectId,
      projectName,
      source: 1,
      orderSource: this.orderSource,
      repairArea: this.buildingName,
      addressDetail: this.addressDetail,
      repairTypeId: this.checkedRepairType[0].value as number,
      repairTypeName: this.checkedRepairType[0].label,
      workLevel: this.workLevel,
      content: this.content,
      deviceAddRequestList: [],
      attachmentList
    })
    this.loading = false
    if (res.code === 200) {
      promptAction.showToast({ message: '创建成功' })
      router.replaceUrl({ url: 'pages/WorkOrder/Pool' })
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
  @Styles formItemStyle() {
    .width('100%')
    .height(60)
    .border({ width: { bottom: 1 }, color: '#F1F1F1' })
  }
  build() {
    Column() {
      NavLayout({ title: '新建工单' }) {
        Column() {
          Column() {
            Header('工单信息')
            Row() {
              Label('起单来源', true)
              Picker({
                options: [...this.sourceOptions],
                arrowIcon: '\ue687',
                arrowSize: 14,
                arrowColor: '#80333333',
                value: this.orderSource,
                onChange: (v) => { this.orderSource = v as number },
                onOpen: () => {
                  this.sourceOptions = generateMapToOptions(ORDER_SOURCE_MAP)
                }
              })
            }
            .justifyContent(FlexAlign.SpaceBetween)
            .formItemStyle()
            Row() {
              Label('报修楼栋', true)
              Selector({
                options: this.buildingList,
                arrowIcon: '\ue687',
                arrowSize: 14,
                arrowColor: '#80333333',
                showSearch: true,
                value: this.buildingId,
                onChange: (v, label) => {
                  this.buildingId = v as number
                  this.buildingName = label as string
                },
                onOpen: () => {
                  this.onOpenBuilding()
                }
              })
            }
            .justifyContent(FlexAlign.SpaceBetween)
            .formItemStyle()
            Row() {
              TextArea({ placeholder: '请输入详细地址，100字以内', text: $$this.addressDetail })
                .maxLength(100)
                .showCounter(true)
                .width('100%')
                .height(120)
                .borderRadius(4)
                .margin({ top: 16 })
                .fontSize(14)
                .placeholderColor('#6e333333')
                .placeholderFont({ size: 14 })
            }
          }
          .cardStyle()
          Column() {
            Header('维修内容')
            Row() {
              Label('维修种类', true)
              TreeSelector({
                data: this.typeTree,
                mode: 'simple',
                arrowIcon: '\ue687',
                arrowSize: 14,
                arrowColor: '#80333333',
                onOpen: async () => { await this.onOpenRepairType() },
                value: this.repairTypeValue,
                onChange: (v, items) => { this.onChangeRepairType(v as string[], items as TreeNodeBean<ResRepairTypeList>[]) }
              })
            }
            .justifyContent(FlexAlign.SpaceBetween)
            .formItemStyle()
            Row() {
              Label('关联设备')
              Selector({
                options: [...this.buildingList],
                arrowIcon: '\ue687',
                arrowSize: 14,
                arrowColor: '#80333333',
                showSearch: true,
                onOpen: () => {
                  this.onOpenBuilding()
                }
              })
            }
            .justifyContent(FlexAlign.SpaceBetween)
            .formItemStyle()
            Row() {
              Label('维修等级', true)
              Picker({
                options: [...this.levelOptions],
                arrowIcon: '\ue687',
                arrowSize: 14,
                arrowColor: '#80333333',
                value: this.workLevel,
                onChange: (v) => { this.workLevel = v as number },
                onOpen: () => {
                  this.levelOptions = generateMapToOptions(WORK_LEVEL_MAP)
                }
              })
            }
            .justifyContent(FlexAlign.SpaceBetween)
            .formItemStyle()
            Column() {
              Row() {
                Label('报修内容', true)
              }
              .width('100%')
              .margin({ top: 20 })
              .justifyContent(FlexAlign.Start)
              TextArea({ placeholder: '请描述报修需求，100字以内', text: $$this.content })
                .maxLength(100)
                .showCounter(true)
                .width('100%')
                .height(120)
                .borderRadius(4)
                .margin({ top: 16 })
                .fontSize(14)
                .placeholderColor('#6e333333')
                .placeholderFont({ size: 14 })
            }
            Column() {
              Row() {
                Label('相关图片')
                Text('支持jpg/jpeg/png格式，最多可选5张')
                  .fontSize(12)
                  .fontColor('#6e333333')
              }
              .width('100%')
              .margin({ top: 20 })
              .justifyContent(FlexAlign.SpaceBetween)
              Row() {
                PhotoPicker({ maxCount: 5, value: this.photoUris, onChange: (uris: string[]) => { this.photoUris = uris } })
              }
              .width('100%')
              .margin({ top: 10 })
            }
          }
          .cardStyle()
          Row() {
            GradientButton({
              text: '保存',
              loading: this.loading,
              onclick: () => { this.onSubmit() }
            })
          }
        }
        .width('100%')
        .padding({ top: 14, bottom: 14, left: 12, right: 12 })
      }
    }
    .width('100%')
    .height('100%')
    .expandSafeArea()
    .linearGradient({ angle: 180, colors: [['#E4EBF8', 0], ['#8cffffff', 1]], direction: GradientDirection.Bottom })
  }
}