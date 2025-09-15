import HTTP from "../server/http"
import { ResUserInfo } from "./types/user"

export const getUserInfoApi = () => {
  return HTTP.GET<ResUserInfo>('/account/app/user/personInfo')
}