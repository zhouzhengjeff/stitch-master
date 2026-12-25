/** §6.5 API 客户端：基于原生 fetch 封装，自动提取 data 字段、注入 Bearer token、处理 401/403 */

const TOKEN_KEY = 'access_token'

export const tokenStorage = {
  set(token: string) { localStorage.setItem(TOKEN_KEY, token) },
  get() { return localStorage.getItem(TOKEN_KEY) },
  remove() { localStorage.removeItem(TOKEN_KEY) },
}

export interface PageResult<T> {
  items: T[]
  total: number
  page: number
  page_size: number
}

export interface PageParams {
  page?: number
  page_size?: number
  keyword?: string
}

export class ApiError extends Error {
  code: number
  constructor(code: number, message: string) {
    super(message)
    this.code = code
  }
}

type Method = 'GET' | 'POST' | 'PUT' | 'DELETE'

class ApiClient {
  private buildUrl(path: string, params?: Record<string, unknown>): string {
    const url = new URL(path, window.location.origin)
    if (params) {
      for (const [k, v] of Object.entries(params)) {
        if (v !== undefined && v !== null && v !== '') url.searchParams.set(k, String(v))
      }
    }
    return url.toString()
  }

  private async request<T>(method: Method, path: string, params?: Record<string, unknown>, body?: unknown): Promise<T> {
    const headers: Record<string, string> = { 'Content-Type': 'application/json' }
    const token = tokenStorage.get()
    if (token) headers['Authorization'] = `Bearer ${token}`

    const res = await fetch(this.buildUrl(path, params), {
      method,
      headers,
      body: body === undefined ? undefined : JSON.stringify(body),
    })

    // HTTP 状态 401：清 token 跳登录
    if (res.status === 401) {
      tokenStorage.remove()
      window.location.assign('/login')
      throw new ApiError(401, '登录已失效，请重新登录')
    }

    const json = await res.json().catch(() => null)
    if (json === null || typeof json !== 'object') {
      throw new ApiError(res.status, `请求失败（HTTP ${res.status}）`)
    }
    // 业务码 401：同样清 token 跳登录（§7.2 方案 B）
    if (json.code === 401) {
      tokenStorage.remove()
      window.location.assign('/login')
      throw new ApiError(401, json.message || '登录已失效，请重新登录')
    }
    // 业务码 403：弹提示，不跳登录（§5.3）
    if (json.code === 403) {
      throw new ApiError(403, json.message || '无权限执行该操作')
    }
    if (json.code !== 200 && json.code !== 0) {
      throw new ApiError(json.code, json.message || '请求失败')
    }
    return json.data as T
  }

  get<T>(path: string, params?: Record<string, unknown>) { return this.request<T>('GET', path, params) }
  post<T>(path: string, body?: unknown) { return this.request<T>('POST', path, undefined, body) }
  put<T>(path: string, body?: unknown) { return this.request<T>('PUT', path, undefined, body) }
  delete<T>(path: string) { return this.request<T>('DELETE', path) }
}

export const apiClient = new ApiClient()
