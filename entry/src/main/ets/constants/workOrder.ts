export const WORK_LEVEL_MAP = new Map([
  ['1', '紧急'],
  ['2', '重要'],
  ['3', '一般'],
  ['4', '低']
])

export const WORK_LEVEL_COLOR = new Map([
  ['1', '#F1795D'],
  ['2', '#F8B250'],
  ['3', '#82C1FB'],
  ['4', '#81E4D7'],
])

export const ORDER_SOURCE_MAP = new Map([
  [1, '内部'],
  [2, '客户'],
  // [3, '品质核查'],
  [4, '巡检工单'],
  [5, '保养工单'],
  [6, '核查工单']
])

export const ALARM_LEVEL_MAP = new Map([
  ['DANGER', '危险'],
  ['MAJOR', '重要'],
  ['MINOR', '次要'],
  ['WARN', '警告'],
  ['UNSURE', '不确定']
])

export enum BUSINESS_CODE_ENUM {
  /** 发起 */
  START = 'START',
  /** 待接单 */
  GD_DJD = 'GD_DJD',
  /** 与客户上门联系 */
  GD_SMLX = 'GD_SMLX',
  /** 维修处理 */
  GD_WXCL = 'GD_WXCL',
  /** 完成确认 */
  GD_WCQR = 'GD_WCQR',
  /** 主管处理 */
  GD_ZGCL = 'GD_ZGCL',
  /** 已完成 */
  GD_END = 'GD_END',
  /** 已关闭 */
  GD_CLOSED = 'GD_CLOSED',
  /** 处理 */
  GD_CLZ = 'GD_CLZ',
  /** 已处理 */
  GD_YCL = 'GD_YCL',
}