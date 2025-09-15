import { getTodoListApi } from '../../../api/task'
import { checkPlanList, inspectionTaskVO, maintenanceTaskVO, todoWorkOrderVOList } from '../../../api/types/task'
import Empty from '../../../components/Empty'

interface TodoItemProps {
  title: string
  total: number
  content: string
  time: string
}

@Component
export default struct TodoList {
  @State listCount: number = 0;
  @State workOrderList: todoWorkOrderVOList = [];
  @State inspectionTaskList: inspectionTaskVO = [];
  @State maintenanceTaskList: maintenanceTaskVO = [];
  @State checkPlanList: checkPlanList = [];

  aboutToAppear(): void {
    getTodoListApi({ orderType: 'todo' }).then(res => {
      if (res.code === 200) {
        this.listCount = res.data.listCount
        this.workOrderList = res.data.todoWorkOrderVOList
        this.inspectionTaskList = res.data.inspectionTaskVO
        this.maintenanceTaskList = res.data.maintenanceTaskVO
        this.checkPlanList = res.data.checkPlanList
      }
    })
  }

  @Builder TodoItem(props: TodoItemProps) {
    Column() {
      Row() {
        Row() {
          Text('\ue65c')
            .fontFamily('iconfont')
            .fontColor('#A3A3A3')
            .fontSize(16)
            .margin({ right: 6 })
          Text(props.title)
            .fontSize(14)
            .fontWeight(600)
            .fontColor('#333333')
            .lineHeight(20)
        }
        Row() {
          Text(`${props.total}`)
            .height(20)
            .fontSize(13)
            .fontColor('#EF6B4D')
            .backgroundColor('#FFEFEC')
            .borderRadius(4)
            .textAlign(TextAlign.Center)
            .lineHeight(18)
            .padding({ left: 6, right: 6 })
          Text('\ue626')
            .fontFamily('iconfont')
            .fontColor('#EF6B4D')
            .fontSize(12)
            .margin({ left: 5 })
        }
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      Row() {
        Column() {
          Text(props.content)
            .width(224)
            .height(40)
            .lineHeight(22)
            .maxLines(2)
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .fontSize(14)
            .fontColor('#333333')
          Row() {
            Text('\ue621')
              .fontFamily('iconfont')
              .fontSize(13)
              .fontColor('#A3A3A3')
              .margin({ right: 6 })
            Text(props.time)
              .fontSize(12)
              .fontColor('#A3A3A3')
          }
          .width(224)
          .margin({ top: 16 })
          .justifyContent(FlexAlign.Start)
        }
        Text('待处理')
          .width(63)
          .height(22)
          .border({ width: 1, color: '#FFA48F', style: BorderStyle.Solid, radius: 12 })
          .fontSize(12)
          .fontColor('#EF6B4D')
          .textAlign(TextAlign.Center)
          .lineHeight(18)
      }
      .width('100%')
      .height(92)
      .backgroundColor('#FCFBFE')
      .borderRadius(7)
      .margin({ top: 10 })
      .justifyContent(FlexAlign.SpaceBetween)
      .padding({ left: 12, right: 12 })
    }
    .width('100%')
    .margin({ bottom: 12 })
    .padding({ top: 14, bottom: 16, left: 13, right: 13 })
    .backgroundColor(Color.White)
    .borderRadius(8)
    .shadow({ radius: vp2px(10), offsetX: vp2px(2), offsetY: vp2px(2), color: '#66dbdbdb' })
  }
  build() {
    Column() {
      Row() {
        Text(`待办（${this.listCount}）`)
          .lineHeight(22)
          .fontSize(16)
          .fontColor('#333333')
          .fontWeight(600)
        Row() {
          Text('全部')
            .fontSize(14)
            .fontColor('#333333')
          Text('\ue687')
            .fontSize(14)
            .fontFamily('iconFont')
            .fontColor('#333333')
            .margin({ left: 6 })
        }
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .margin({ top: 16, bottom: 10 })
      if (this.workOrderList.length) {
        this.TodoItem({
          title: '工单任务',
          total: this.workOrderList.length,
          content: this.workOrderList[0].content,
          time: this.workOrderList[0].initiationTime
        })
      }
      if (this.inspectionTaskList.length) {
        this.TodoItem({
          title: '巡检任务',
          total: this.inspectionTaskList.length,
          content: this.inspectionTaskList[0].planName,
          time: this.inspectionTaskList[0].createTime
        })
      }
      if (this.maintenanceTaskList.length) {
        this.TodoItem({
          title: '保养任务',
          total: this.maintenanceTaskList.length,
          content: this.maintenanceTaskList[0].planName,
          time: this.maintenanceTaskList[0].createTime
        })
      }
      if (this.checkPlanList.length) {
        this.TodoItem({
          title: '核查任务',
          total: this.checkPlanList.length,
          content: this.checkPlanList[0].planName,
          time: this.checkPlanList[0].createTime
        })
      }
      if (this.listCount === 0) {
        Empty()
          .margin({ top: 80 })
          .height(110)
      }
    }
  }
}