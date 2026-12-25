/** §6.4 数据服务层开关：严格字符串比较 !== 'false'（关闭 Mock 必须写 VITE_USE_MOCK=false） */
export const USE_MOCK = import.meta.env.VITE_USE_MOCK !== 'false'

/** §6.4 注意：默认值必须带 /v1，否则全部请求 404 */
export const API_BASE = import.meta.env.VITE_API_BASE || 'http://localhost:8080/api/v1'
