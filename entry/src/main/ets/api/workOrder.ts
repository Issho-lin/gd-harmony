import HTTP from "../server/http"
import {
  ReqAddRepairOrder,
  ReqAlarmOrderDetail,
  ReqCompleteTask,
  ReqContactCustomer,
  ReqForwardUser,
  ReqMyOrder,
  ReqRepairOrderHandle,
  ReqWorkOrderPoolPages,
  ResAlarmOrderDetail,
  ResEmployeeUser,
  ResForwardUser,
  ResMyOrder,
  ResRepairOrderDetail,
  ResRepairOrderHandle,
  ResRepairTypeList,
  ResWorkOrderPool
} from "./types/workOrder"

/** 工单池分页 */
export const getWorkOrderPoolPagesApi = (params : ReqWorkOrderPoolPages) => {
  return HTTP.GET<{
    total : number
    data : ResWorkOrderPool[]
  }>('/facility/workOrderPool/poolPage', params)
}

/** 维修工单详情 */
export const getRepairOrderDetailApi = (params : { id : number }) => {
  return HTTP.GET<ResRepairOrderDetail>('/facility/workOrderPool/repairDetails', params)
}

/** 维修处理查询 */
export const getRepairOrderHandleListApi = (params : { id : number }) => {
  return HTTP.GET<ResRepairOrderHandle>('/facility/workOrderPool/repairCheckDetails', params)
}

/** 查询维修种类列表 */
export const getRepairTypeListApi = () => {
  return HTTP.GET<ResRepairTypeList[]>('/facility/workRepairType/getRepairTypeList')
}

/** 维修处理确认 */
export const repairOrderHandleApi = (params : ReqRepairOrderHandle) => {
  return HTTP.POST('/facility/workOrderPool/repairCheck', params)
}

/** 工单执行流程 */
export const completeTaskApi = (params : ReqCompleteTask) => {
  return HTTP.POST('/facility/workOrderFlow/completeTask', params)
}

/** 获取转交人 */
export const getForwardUserByIdApi = (params : ReqForwardUser) => {
  return HTTP.GET<ResForwardUser[]>('/workflow/procDefConfig/task/getTransferUsers', params)
}

/** 获取员工 */
export const getEmployeeUserByIdApi = (params : { projectId : number }) => {
  return HTTP.GET<ResEmployeeUser[]>('/account/gdUser/getEmployeeUserById', params)
}

/** 告警工单详情 */
export const getAlarmOrderDetailApi = (params : ReqAlarmOrderDetail) => {
  return HTTP.GET<ResAlarmOrderDetail>('/facility/workOrderPool/alarmDetails', params)
}

/** 联系客户上门 */
export const contactCustomerApi = (params : ReqContactCustomer) => {
  return HTTP.POST('/facility/workOrderPool/orderCheckFlag', params)
}

/** 我的工单 */
export const getMyOrderApi = (params : ReqMyOrder) => {
  return HTTP.GET<{ data : ResMyOrder[], total: number }>('/facility/workOrderPool/myAppOrder', params)
}

/** 新增维修工单 */
export const createRepairOrderApi = (params : ReqAddRepairOrder) => {
  return HTTP.POST('/facility/workOrderPool/saveRepairOrder', params)
}