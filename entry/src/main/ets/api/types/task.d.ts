export type ReqTodoList = {
  orderType: 'todo' | 'done'
}

export type todoWorkOrderVOList = {
  id: number
  typeCode: string
  workLevel: string
  content: string
  initiationTime: string
  businessCode: string
  businessName: string
}[]

export type inspectionTaskVO = {
  id: number
  taskCode: string
  planId: number
  projectId: number
  projectName: string
  planName: string
  startDate: string
  endDate: string
  startTime: string
  endTime: string
  taskStatus: number
  createTime: string
}[]

export type maintenanceTaskVO = inspectionTaskVO

export type checkPlanList = {
  id: number
  planName: string
  createTime: string
  remark: string
  planStatus: number
}[]

export type ResTodoList = {
  listCount: number
  todoWorkOrderVOList: todoWorkOrderVOList
  inspectionTaskVO: inspectionTaskVO
  maintenanceTaskVO: maintenanceTaskVO
  checkPlanList: checkPlanList
}