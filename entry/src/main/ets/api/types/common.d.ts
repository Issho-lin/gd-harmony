export type ResMenuAuthentication = {
  resId : string
  resName : string
  resUrl : string
  resCode : string
  sort : number
};

export type ReqSubMenuAuthentication = {
  projectId : number
  parentId : string
};

export type ResSubMenuAuthentication = {
  resId : string
  parentId : string
  resName : string
  resCode : string
  resUrl : string
  icon?: string
  sort : number
  children : ResSubMenuAuthentication[]
}

export type ResBuilding = {
  id: number
  code: string
  name: string
};

export type ResEmployeeUser = {
  userId : number
  userName : string
}