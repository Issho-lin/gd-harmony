export type ReqLogin = {
  username : string
  access : string
  grant_type : 'app_password'
}

export type ResLogin = {
  code: number
  access_token: string
  token_type: string
  expires_in: number
  scope: string
  userType: number
  userId: number
}