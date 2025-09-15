import { http } from '@kit.NetworkKit';
import { BASE_URL } from './host'
import { promptAction, router } from '@kit.ArkUI';
import Store from '../store';
import { BusinessError, request as fileRequest } from '@kit.BasicServicesKit';
import { Context } from '@kit.AbilityKit';
import { fileIo } from '@kit.CoreFileKit';
import { AccountUploadUrl } from '../api/upload';

export interface IResponse<T> {
  data : T
  code : number
  message : string
}

const httpRequest = http.createHttp();

httpRequest.on('headersReceive', (header: Object) => {
  console.info('header: ' + JSON.stringify(header));
});

interface DefaultHttpRequestHeader {
  'content-type': string;
  Authorization?: string;
}

export default function <T>(url: string, options: http.HttpRequestOptions) {
  const header: DefaultHttpRequestHeader = {
    'content-type': 'application/json'
  }
  const token = Store.get('token')
  if (token && !url.endsWith('/auth2/oauth/token')) {
    header.Authorization = `Bearer ${token}`
  }
  if (options.header) {
    options.header = Object.assign(header, options.header)
  } else {
    options.header = header
  }
  const requestUrl = BASE_URL + '/api' + url
  return new Promise<IResponse<T>>((resolve, reject) => {
    httpRequest.request(requestUrl, options).then(res => {
      const data = (typeof res.result === 'string' ? JSON.parse(res.result) : res.result) as IResponse<T>
      console.log('http_request url：', requestUrl)
      console.log('http_request options：', JSON.stringify(options))
      console.log('http_request response：', JSON.stringify(data))
      if (data.code !== 200 && data.message) {
        console.log('======')
        promptAction.showToast({
          message: data.message,
          duration: 1500
        })
      }
      if (data.code === 110 || data.code === 401) {
      //   回到登录页
        router.pushUrl({ url: 'pages/Login/Index' })
        router.clear()
      }
      resolve(data)
    }).catch((err) => {
      promptAction.showToast({
        message: '服务响应失败',
        duration: 1500
      })
      reject(err)
    })
  })
}


export interface UploadConfig {
  url?: string
  fileUris: string[]
  filename?: string
  data?: { name: string, value: string }[]
  onProgress?: (uploadedSize: number, totalSize: number) => void
  onComplete?: (taskStates: Array<fileRequest.TaskState>) => void
  onSuccess?: (rst: IResponse<string>) => void
}
export async function uploadFile(context: Context, params: UploadConfig) {
  if (!params.fileUris?.length) {
    return new Promise<{ filePath: string, fileName: string }[]>(resolve => { resolve([]) })
  }
  const url = params.url ?? AccountUploadUrl
  const name = params.filename ?? 'file'

  const files = params.fileUris.map(item => {
    const segments = item.split('/')
    const filename = segments[segments.length - 1]
    const type = filename.split('.')[1]
    const realUri = context.cacheDir + '/' + filename
    try {
      const file = fileIo.openSync(item, fileIo.OpenMode.READ_ONLY)
      fileIo.copyFileSync(file.fd, realUri)
      fileIo.closeSync(file)
    } catch (err) {

    }
    return { filename, name, uri: `internal://cache/${filename}`, type }
  })

  const token = Store.get('token')
  let uploadTask: fileRequest.UploadTask
  const uploadConfig: fileRequest.UploadConfig = {
    url: BASE_URL + '/api' + url,
    header: { 'content-type': 'multipart/form-data', Authorization: `Bearer ${token}`  },
    method: "POST",
    files,
    data: params.data ?? []
  };
  const uploadResult: { filePath: string, fileName: string }[] = []
  return new Promise<{ filePath: string, fileName: string }[]>((resolve, reject) => {
    fileRequest.uploadFile(context, uploadConfig).then((data: fileRequest.UploadTask) => {
      uploadTask = data
      uploadTask.on('progress', (uploadedSize: number, totalSize: number) => {
        params.onProgress?.(uploadedSize, totalSize)
      })
      uploadTask.on('complete', (taskStates: Array<fileRequest.TaskState>) => {
        params.onComplete?.(taskStates)
      })
      uploadTask.on('headerReceive', (rst: object) => {
        let bodyStr: string = rst['body']
        if (bodyStr) {
          let body: IResponse<string> = JSON.parse(bodyStr)
          params.onSuccess?.(body)
          if (body.code === 200) {
            const segments = body.data.split('/')
            const fileName = segments[segments.length - 1]
            uploadResult.push({
              filePath: body.data,
              fileName
            })
          } else {
            promptAction.showToast({ message: body.message, duration: 1500 })
            reject(new Error('upload fail message: ' + body.message))
            return
          }
          if (uploadResult.length === files.length) {
            resolve(uploadResult)
          }
        }
      });
    }).catch((err: BusinessError) => {
      reject(new Error(`Failed to request the download. Code: ${err.code}, message: ${err.message}`));
    })
  })
}