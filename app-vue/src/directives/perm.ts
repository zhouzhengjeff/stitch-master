/** v-perm 指令：无权限时直接移除元素（§6.8：隐藏而非禁用） */
import type { Directive } from 'vue'
import { permissionStore } from '@/services/permissions/store'

export const permDirective: Directive<HTMLElement, string> = {
  mounted(el, binding) {
    if (!permissionStore.has(binding.value)) {
      el.parentNode?.removeChild(el)
    }
  },
}
