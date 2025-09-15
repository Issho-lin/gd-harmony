export class ObjectUtil {
  static assign<T extends {}, U>(target: T, source: U): T & U{
    return Object.assign(target, source);
  }
}

export const qsStringify = (obj: Object): string => {
  const encode = (value: any): string => encodeURIComponent(value);

  const buildQuery = (key: string, value: any): string => {
    if (value === undefined || value === null) {
      return '';
    }
    if (Array.isArray(value)) {
      return value
        .map(item => `${encode(key)}=${encode(item)}`)
        .join('&');
    }
    return `${encode(key)}=${encode(value)}`;
  };

  const result = Object.entries(obj)
    .map(([key, value]) => buildQuery(key, value))
    .filter(query => query !== '')
    .join('&');

  return result;
}

/**
 * 将map转成 options下拉选择列表
 * @param map
 * @returns
 */
export const generateMapToOptions = <L, V = string | number>(map: Map<V, L>) => {
  return [...map.entries()].map(([value, label]) => ({ value, label }))
}


interface TreeNodeBean<T = object> {
  parentId: string
  id: string
  expand: boolean
  name: string
  child: Array<TreeNodeBean<T>>
  level: number
  extra?: T | null
}
export const reconcileTree = <T>(tree: TreeNodeBean<T>[], arr: TreeNodeBean<T>[]) => {
  if (!tree?.length) {
    return arr
  }
  for (const item of tree) {
    arr.push(item)
    if (Array.isArray(item.child) && item.child.length > 0) {
      reconcileTree(item.child, arr)
    }
  }
  return arr
}

export const getAllTreeNode = <T>(tree: TreeNodeBean<T>[]) => {
  return reconcileTree(tree, [])
}