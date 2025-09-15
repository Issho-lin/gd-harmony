import { Page } from "./type"

export type ReqWorkOrderPoolPages = Page & {
  projectId ?: number
  searchKey ?: string
  businessCode ?: string
  /** 时间类型，1:当天 2:近7天 3：近30天 4：近1年；默认近七天 */
  timeType ?: number
  startTime ?: string
  endTime ?: string
  /** 项目/楼栋 */
  repairArea ?: string
}

export type ResWorkOrderPool = {
  id : number
  projectId : number
  projectName : string
  tenantId : number
  workCode : string
  typeCode : string
  typeName : string
  content : string
  initiator : number
  initiatorName : string
  repairArea : string
  addressDetail : string
  address : string
  /** 起单来源，1:内部,2:客户 */
  orderSource : number
  /** 工单来源,0-web,1-app,2-小程序 */
  source : number
  finishTime : string
  workStatus : number
  createTime : string
  createUser : string
  updateTime : string
  updateUser : string
  procInstId : string
  taskId : number
  currentHandler : string
  repairPerson : string
  initiationTime : string
  businessCode : string
  businessName : string
  initiatorMobile : string
  workFlowBusiness : {
    closed : boolean
    taskHandler : boolean
    taskId : string
    choiceNextAssignee : number
    businessCode : string
    businessName : string
    procInstId : string
    grabMode : number
    dispatchMode : number
  }
}

export type RepairType = {
  id : number
  name : string
  manHour : number
  showManHour : string
}
export type RepairPerson = {
  id : number
  workOrderId : number
  repairStaffId : number
  repairStaffName : string
  manHour : number
  showManHour : string
}
export type MaterialsRecord = {
  id : number
  materialName : string
  outboundNum : number
}
export type ResRepairOrderHandle = {
  /** 维修类型 */
  workRepairCheckVO : {
    totalWorkHour : number
    repairTypeList : RepairType[]
  }
  /** 维修人员 */
  workRepairCheckStaffRecordsVO : {
    realTotalWorkHour : number
    repairPersonList : RepairPerson[]
  }
  /** 维修材料 */
  materialsRecordInfoVOList : MaterialsRecord[]
}

export type WorkFlowBusiness = {
  closed : boolean
  taskHandler : boolean
  taskId : string
  choiceNextAssignee : number
  businessCode : string
  businessName : string
  procInstId : string
  grabMode : number
  dispatchMode : number
}

export type WorkOrderFile = {
  id : number
  businessCode : string
  createTime : string
  creator : number
  fileName : string
  filePath : string
  workOrderHandledId : number
  workOrderId : number
}
export type RepairRecordList = {
  repairTypeList : RepairType[]
  repairPersonList : RepairPerson[]
  workOrderFileList : WorkOrderFile[]
  handleDesc : string
}

export type ResRepairOrderDetail = {
  repairDetailsInfoVO : {
    id : number
    workCode : string
    businessCode : string
    businessName : string
    initiatorName : string
    initiatorMobile : string
    createTime : string
    projectId : number
    projectName : string
    orderSource : number
    currentHandler : string
  }
  repairContentVO : {
    repairTypeName : string
    /** 维修等级：1：紧急:2：重要:3：一般:4：低优先级 */
    workLevel : number
    repairAddress : string
    repairDes : string
    repairFile : {
      id : number
      workOrderId : number
      businessCode : string
      fileName : string
      filePath : string
      creator : number
      createTime : number
      modifier : number
      updateTime : number
    }[]
  }
  repairTypeList : RepairType[]
  repairPersonList : RepairPerson[]
  repairDeviceInfoVO : any
  repairDesInfoVO : {
    handleDesc : string
    workOrderFileList : {
      id : number
      fileName : string
      filePath : string
    }[]
  }
  workFlowBusiness : WorkFlowBusiness
  deviceInfoList : {
    id : string
    deviceName : string
    deviceCode : string
  }[]
  repairRecordList : RepairRecordList[]
}
export type ResRepairTypeList = {
  id : number
  name : string
  manHour : number
  cost : number
  sort : number
  /** 是否开放使用；0-不开放，1-开放 */
  isOpen : number
  childTree : ResRepairTypeList[]
}

export type RepairPersonList = {
  repairStaffId : number
  repairStaffName : string
  manHour : number
}
export type RepairTypeList = {
  id : number
  name : string
}
export type AttachmentList = {
  fileName: string
  filePath: string
}

export type ReqRepairOrderHandle = {
  id : number
  repairTypeList : RepairTypeList[]
  repairPersonList : RepairPersonList[]
  handleDesc: string
  attachmentList: AttachmentList[]
  taskParam : {
    procInstId : string
    taskId : string
    /** 审批类型审批类型， 0转办 1通过  3不通过 4驳回 5取消 */
    approveType : number
    businessId : number
    handleDesc : string
    businessCode : string
    businessName : string
    operate : string
    nextTaskUserList : {
      userId : number
      userName : string
      /** 处理人类型：0-人员；1-岗位 */
      userType : number
    }[]
  }
}

export type ReqCompleteTask = {
  procInstId : string
  taskId : string
  /** 0转办；1通过；4驳回；5（关闭取消 */
  approveType : number
  businessId : number
  businessCode : string
  businessName : string
  nextTaskUserList : {
    userId : number
    userName : string
    userType : number
  }[]
  handleDesc : string
  operate : string
  turnAssignee ?: string
  turnAssigneeName ?: string
  handleAttachmentList?: {
    fileName: string
    filePath: string
  }[]
}

export type ReqForwardUser = {
  projectId : number
  taskId ?: string
  procInstId ?: string
}

export type ResForwardUser = {
  userId : number
  userName : string
}

export type ResEmployeeUser = {
  userId : number
  userName : string
}

export type ReqAlarmOrderDetail = {
  id : number
  typeCode : string
}
export type HandleAttachment = { filePath : string }
export type HandleDetail = {
  handleDesc : string
  handleAttachmentList : HandleAttachment[]
}
export type ResAlarmOrderDetail = {
  alarmDetailsInfoVO : {
    id : number
    workCode : string
    businessCode : string
    businessName : string
    createTime : string
    currentHandler : string
  }
  initiatorVO : {
    id : number
    initiatorName : string
    initiatorMobile : string
  }
  alarmInfo : {
    id : number
    workOrderId : number
    /** 告警级别 危险:DANGER 重要:MAJOR 次要:MINOR 警告:WARN 不确定:UNSURE */
    alarmLevel : string
    alarmProperty : string
    alarmPropertyName : string
    alarmThreshold : string
    reportedValue : string
    alarmTime : string
    filePath : string
    content : string
  }
  deviceInfo : {
    id : number
    workOrderId : number
    categoryId : string
    categoryName : string
    subCategoryId : string
    subCategoryName : string
    deviceId : number
    deviceName : string
    deviceCode : string
    deviceLocation : string
  }
  workFlowBusiness : WorkFlowBusiness
  handleDetailList : HandleDetail[]
}

export type ReqContactCustomer = {
  id : number
  /** 上门确认标识，1：上门确认，2：电话确认 */
  checkFlag : number
  taskParam : ReqRepairOrderHandle['taskParam']
  attachmentList : {
    fileName : string
    filePath : string
  }[]
}

export type ReqMyOrder = Page & {
  projectId : number
  /** 1：我受理的，2：我提交的 3：我协助的 */
  myAppWorkOrderType : number
  /** 1：时间正序，2：时间倒序 */
  timeType ?: number
  handleFlag?: number
  businessCode ?: string
}
export type ResMyOrder = {
  id : number
  projectId : number
  projectName : string
  tenantId : number
  workCode : string
  typeCode : string
  typeName : string
  content : string
  initiator : number
  initiatorName : string
  repairArea : string
  addressDetail : string
  address : string
  /** 起单来源，1:内部,2:客户 */
  orderSource : number
  /** 工单来源,0-web,1-app,2-小程序 */
  source : number
  finishTime : string
  workStatus : number
  createTime : string
  createUser : string
  updateTime : string
  updateUser : string
  procInstId : string
  taskId : number
  currentHandler : string
  repairPerson : string
  initiationTime : string
  businessCode : string
  businessName : string
  initiatorMobile : string
  workFlowBusiness : {
    closed : boolean
    taskHandler : boolean
    taskId : string
    choiceNextAssignee : number
    businessCode : string
    businessName : string
    procInstId : string
    grabMode : number
    dispatchMode : number
  }
}

export type ReqAddRepairOrder = {
  projectId : number
  projectName : string
  repairArea : string
  addressDetail : string
  /** 起单来源，1:内部,2:客户 */
  orderSource : number
  /** 工单来源,0-web,1-app,2-小程序 */
  source : number
  repairTypeId : number
  repairTypeName : string
  content : string
  /** 工单等级：1：紧急:2：重要:3：一般:4：低优先级 */
  workLevel : number
  deviceAddRequestList : {
    id : number
    deviceNumber : string
    deviceName : string
  }[]
  attachmentList : {
    fileName : string
    filePath : string
  }[]
}