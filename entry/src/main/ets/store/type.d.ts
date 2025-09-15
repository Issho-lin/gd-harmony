export interface StoreData {
  agreePrivacy?: boolean
  token?: string
  account?: string
  password?: string
  userId?: number
  projectId?: number
  projectName?: string
  longitude?: string
  latitude?: string
  pageEventId?: number
}

export enum CacheKeys {
  agreePrivacy,
  token ,
  account,
  password,
  userId,
  projectId,
  projectName
}