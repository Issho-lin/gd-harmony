import HTTP from "../server/http"
import { ReqTodoList, ResTodoList } from "./types/task"

/** 全部任务，待办已办 */
export const getTodoListApi = (params: ReqTodoList) => {
  return HTTP.GET<ResTodoList>('/facility/maintenance/plan/queryTodoAndDoneList', params)
}