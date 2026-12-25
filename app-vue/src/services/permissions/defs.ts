/** §5.5 权限编码全清单（56 个）——单一事实来源 */

export interface PermDef {
  code: string
  name: string
  module: string
}

export const PERMISSION_DEFS: PermDef[] = [
  // Agent（8）
  { code: 'agent:read', name: '查看 Agent', module: 'Agent' },
  { code: 'agent:create', name: '创建 Agent', module: 'Agent' },
  { code: 'agent:update', name: '编辑 Agent', module: 'Agent' },
  { code: 'agent:delete', name: '删除 Agent', module: 'Agent' },
  { code: 'agent:run', name: '启动/停止 Agent', module: 'Agent' },
  { code: 'agent:publish', name: '发布版本', module: 'Agent' },
  { code: 'agent:version', name: '查看版本历史', module: 'Agent' },
  { code: 'agent:rollback', name: '回滚版本', module: 'Agent' },
  // 模型（4）
  { code: 'model:read', name: '查看模型', module: '模型' },
  { code: 'model:create', name: '创建模型', module: '模型' },
  { code: 'model:update', name: '编辑模型', module: '模型' },
  { code: 'model:delete', name: '删除模型', module: '模型' },
  // 供应商（5）
  { code: 'provider:read', name: '查看供应商', module: '供应商' },
  { code: 'provider:create', name: '创建供应商', module: '供应商' },
  { code: 'provider:update', name: '编辑供应商', module: '供应商' },
  { code: 'provider:delete', name: '删除供应商', module: '供应商' },
  { code: 'provider:test', name: '测试连接', module: '供应商' },
  // Prompt（6）
  { code: 'prompt:read', name: '查看 Prompt', module: 'Prompt' },
  { code: 'prompt:create', name: '创建 Prompt', module: 'Prompt' },
  { code: 'prompt:update', name: '编辑 Prompt', module: 'Prompt' },
  { code: 'prompt:delete', name: '删除 Prompt', module: 'Prompt' },
  { code: 'prompt:publish', name: '发布新版本', module: 'Prompt' },
  { code: 'prompt:rollback', name: '回滚版本', module: 'Prompt' },
  // 知识库（13）
  { code: 'knowledge:read', name: '查看知识库', module: '知识库' },
  { code: 'knowledge:create', name: '创建知识库', module: '知识库' },
  { code: 'knowledge:update', name: '编辑知识库', module: '知识库' },
  { code: 'knowledge:delete', name: '删除知识库', module: '知识库' },
  { code: 'knowledge:config', name: '编辑分段/检索配置', module: '知识库' },
  { code: 'knowledge:document:upload', name: '上传文档', module: '知识库' },
  { code: 'knowledge:document:read', name: '查看文档', module: '知识库' },
  { code: 'knowledge:document:delete', name: '删除文档', module: '知识库' },
  { code: 'knowledge:document:retry', name: '重试解析', module: '知识库' },
  { code: 'knowledge:segment:read', name: '查看分段', module: '知识库' },
  { code: 'knowledge:segment:update', name: '编辑分段', module: '知识库' },
  { code: 'knowledge:segment:delete', name: '删除分段', module: '知识库' },
  { code: 'knowledge:retrieval-test', name: '检索测试', module: '知识库' },
  // 工具（6）
  { code: 'tool:read', name: '查看工具', module: '工具' },
  { code: 'tool:create', name: '创建工具', module: '工具' },
  { code: 'tool:update', name: '编辑工具', module: '工具' },
  { code: 'tool:delete', name: '删除工具', module: '工具' },
  { code: 'tool:enable', name: '启用/禁用工具', module: '工具' },
  { code: 'tool:test', name: '测试工具', module: '工具' },
  // 系统-用户（5）
  { code: 'system:user:list', name: '查看用户', module: '系统-用户' },
  { code: 'system:user:create', name: '创建用户', module: '系统-用户' },
  { code: 'system:user:update', name: '编辑用户', module: '系统-用户' },
  { code: 'system:user:delete', name: '删除用户', module: '系统-用户' },
  { code: 'system:user:assign-role', name: '分配用户角色', module: '系统-用户' },
  // 系统-角色（5）
  { code: 'system:role:list', name: '查看角色', module: '系统-角色' },
  { code: 'system:role:create', name: '创建角色', module: '系统-角色' },
  { code: 'system:role:update', name: '编辑角色', module: '系统-角色' },
  { code: 'system:role:delete', name: '删除角色', module: '系统-角色' },
  { code: 'system:role:assign-permission', name: '分配角色权限', module: '系统-角色' },
  // 系统-权限（4）
  { code: 'system:permission:list', name: '查看权限', module: '系统-权限' },
  { code: 'system:permission:create', name: '创建权限', module: '系统-权限' },
  { code: 'system:permission:update', name: '编辑权限', module: '系统-权限' },
  { code: 'system:permission:delete', name: '删除权限', module: '系统-权限' },
]

export const ALL_PERMISSION_CODES = PERMISSION_DEFS.map((p) => p.code)
