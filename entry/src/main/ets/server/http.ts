import { http } from '@kit.NetworkKit';
import { qsStringify } from '../utils/tool';
import request, { IResponse } from './interceptor';


export default class HTTP {
  static GET<T = null>(url: string, data?: string | Object | ArrayBuffer): Promise<IResponse<T>> {
    return request<T>(url, { extraData: data ? qsStringify(data) : data, method: http.RequestMethod.GET })
  }
  static POST<T = null>(url: string, data?: string | Object | ArrayBuffer): Promise<IResponse<T>> {
    return request<T>(url, { extraData: data, method: http.RequestMethod.POST })
  }
  static PUT<T = null>(url: string, data?: string | Object | ArrayBuffer): Promise<IResponse<T>> {
    return request<T>(url, { extraData: data, method: http.RequestMethod.PUT })
  }
  static DELETE<T = null>(url: string, data?: string | Object | ArrayBuffer): Promise<IResponse<T>> {
    return request<T>(url, { extraData: data, method: http.RequestMethod.DELETE })
  }
  static REQUEST<T = null>(url: string, options: http.HttpRequestOptions): Promise<IResponse<T>> {
    return request<T>(url, options)
  }
}