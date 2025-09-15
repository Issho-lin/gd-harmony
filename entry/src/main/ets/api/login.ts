import HTTP from '../server/http'
import { http } from '@kit.NetworkKit';
import { qsStringify } from '../utils/tool'
import { ReqLogin, ResLogin } from './types/login';

export const loginApi = (params : ReqLogin) => {
  return HTTP.REQUEST('/authcent/auth2/oauth/token', {
    extraData: qsStringify(params),
    method: http.RequestMethod.POST,
    header: {
      'content-type': 'application/x-www-form-urlencoded'
    }
  }) as any as Promise<ResLogin>
}