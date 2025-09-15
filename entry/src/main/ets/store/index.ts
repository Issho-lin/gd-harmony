import { StoreData, CacheKeys } from './type'

export default class Store {
  static init() {
    const cacheKeys: `${CacheKeys}`[] = ['token', 'agreePrivacy', 'account', 'password', 'userId', 'projectId', 'projectName']
    PersistentStorage.persistProps(cacheKeys.map(key => ({ key, defaultValue: null })))
  }
  static get<K extends keyof StoreData>(key: K): StoreData[K] {
    return AppStorage.get(key)
  }
  static set<K extends keyof StoreData>(key: K, value: StoreData[K]) {
    AppStorage.setOrCreate(key, value)
  }
  static delete<K extends keyof StoreData>(key: K) {
    AppStorage.delete(key)
  }
  static batchSet<K extends keyof StoreData>(data: Record<K, StoreData[K]>) {
    const keys = Object.keys(data)
    keys.forEach(k => {
      AppStorage.setOrCreate(k, data[k])
    })
  }
  static clear() {
    AppStorage.clear()
  }
}