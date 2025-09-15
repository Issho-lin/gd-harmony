import HTTP from '../server/http';
import { http } from '@kit.NetworkKit';
import { qsStringify } from '../utils/tool';
import { ReqByProject, ResBuilding, ResUserDefaultProject, ResUserProjects } from './types/project';

export const getUserProjectsApi = () => {
  return HTTP.GET<ResUserProjects[]>('/account/project/getProjectsByUser')
}

export const getBuildingsApi = (params: ReqByProject) => {
  return HTTP.GET<ResBuilding[]>('/account/common/building/list', params)
}

export const setUserDefaultProjectApi = (params: { projectId: number }) => {
  return HTTP.REQUEST<null>('/account/userDefaultProject/app/set', {
    extraData: qsStringify(params),
    method: http.RequestMethod.POST,
    header: {
      'content-type': 'application/x-www-form-urlencoded'
    }
  })
}

export const getUserDefaultProjectApi = () => {
  return HTTP.GET<ResUserDefaultProject>('/account/userDefaultProject/app/get')
}