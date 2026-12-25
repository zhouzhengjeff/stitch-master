/** §6.8 权限缓存：localStorage 键 user_permissions；Mock 模式返回全部权限 */
import { USE_MOCK } from '../config'
import { ALL_PERMISSION_CODES } from './defs'

const KEY = 'user_permissions'

export const permissionStore = {
  get(): string[] {
    if (USE_MOCK) return [...ALL_PERMISSION_CODES]
    try {
      const raw = localStorage.getItem(KEY)
      return raw ? (JSON.parse(raw) as string[]) : []
    } catch {
      return []
    }
  },
  has(code: string): boolean {
    if (USE_MOCK) return true
    return this.get().includes(code)
  },
  set(perms: string[]): void {
    localStorage.setItem(KEY, JSON.stringify(perms))
  },
  clear(): void {
    localStorage.removeItem(KEY)
  },
}
