export type ResUserProjects = {
  projectId : number
  projectName : string
  longitude: string
  latitude: string
}
export type ReqByProject = {
  projectId: number
}
export type ResBuilding = {
  id: number
  code: string
  name: string
}
export type ResUserDefaultProject = {
  projectId: number
  projectCode: string
  projectName: string
  longitude: string
  latitude: string
}