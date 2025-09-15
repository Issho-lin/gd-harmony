import HTTP from '../server/http'
import { ReqSubMenuAuthentication, ResBuilding,
  ResEmployeeUser,
  ResMenuAuthentication, ResSubMenuAuthentication } from './types/common';

export const getMenuAuthenticationApi = () => {
  return HTTP.GET<{ resMenu : ResMenuAuthentication[] }>('/account/res/userAppResOrg');
};

;
export const getSubMenuAuthenticationApi = (params : ReqSubMenuAuthentication) => {
  return HTTP.GET<ResSubMenuAuthentication[]>("/account/res/subAppRes", params);
};


export const getBuildingListApi = (params: { projectId: number }) => {
  return HTTP.GET<ResBuilding[]>('/account/common/building/list', params)
};

export const getEmployeeUserByIdApi = (params : { projectId : number }) => {
  return HTTP.GET<ResEmployeeUser[]>('/account/gdUser/getEmployeeUserById', params)
}