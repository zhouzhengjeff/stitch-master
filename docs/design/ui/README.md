# 融创Agent平台 UI 设计文档

> 这套文档由 `docs/ui/*.html`（10 页静态原型）与 `app-vue/src/styles/global.css` 提取而来。
> 主要文件：
> - **DESIGN.md** · 完整设计系统描述（colors、typography、components、layout + Stitch 生成指南）
> - **SCREENS.md** · 逐页界面要点（布局、表格、抽屉、权限点、交互细节）
> - **tokens.css** · CSS 自定义属性，页面、组件直接 `var(--rc-*)` 调用
> - **README.md** 本文件

---

## 版一次览

| 页面 | 路由 | 角色卡 | 备注 |
|---|---|---|---|
| v0_login.html | /login | ✗ | 登录专属分屏，无侧栏 |
| v1_dashboard.html | / | admin/operator/viewer 角色卡（顶部） | KPI 大盘 |
| v2_agents.html | /agents | ✗ | Agent 列表 + 详情抽屉 / 版本 / 测试 |
| v3_models.html | /models | ✗ | 双 Tab：模型 / 供应商 |
| v4_prompts.html | /prompts | ✗ | 列表 + 版本历史 Tab |
| v5_knowledge.html | /knowledge | ✗ | 上传 / 文档 / 分段 / 检索测试 |
| v6_tools.html | /tools | ✗ | 工具注册 / HTTP Function / MCP |
| v7_conversations.html | /conversations | ✗ | Mock — 后端未实现 |
| v8_analytics.html | /analytics | ✗ | Mock — 后端未实现 |
| v9_system.html | /system | 3 张角色卡 | RBAC：用户 / 角色 / 权限矩阵 / API Key / 审计 / 告警 / 设置 |
| v10_assistant.html | /assistant | ✗（V4 增量，viewer 无菜单） | 智能助手：会话列表（单模型绑定）+ SSE 流式对话 + Mock 模式（`assistant:*` 3 个新权限编码，56→59） |

---

## 设计系统要点

- **侧栏 240px**、**内容区 28px padding**、**header 60px**、**卡片 radius 12px**
- **主强调**：`#EFA47F → #E67E22` 渐变，写入渐变按钮与焦点光环
- **次强调**：`#3498DB` 冷蓝，标记「系统在说话」的位置
- **卡片无阴影**；侧栏深度通过 **深墨蓝 #2C3E50** + **细线 #E8ECF1 / #3A4D62** 实现层次感
- **表单控件 38px**，登录页专用 40px
- **权限徽章等宽字体**（Consolas），无权限按钮 **隐藏**（`perm-btn` + `v-perm` 指令）

---

## 快速引用（实现前端）

```css
/* 引入 tokens.css（或直接 copy 变量到全局） */
@import './tokens.css';

/* 示例用法 */
.sidebar  { width: var(--rc-sidebar-w); background: var(--rc-nav-bg); }
.btn-primary { background: var(--rc-accent-grad); }
.table { font-size: var(--rc-fs-table); }
.badge-run { background: var(--rc-success-bg); color: var(--rc-success); }

/* Vue / React 中：用设计文档 SCREENS.md 按页查组件细节 */
```

---

## 权限体系（后端 56 个）

见 `DESIGN.md §8 组件清单` 中 `🔒 code` 标注。前端实现时：

```js
// 检查单个按钮是否可见
<button v-if="permStore.has('agent:create')" ...>

// 或整块区域
<div v-perm="'system:user:create'">
  ...
</div>
```

后端 V2 落地后，前端按钮改为 **隐藏** 而非 `disabled`（符合「无权限即不可见」的产品哲学）。

---

## Mock 页面清单（后端 V2 迭代目标）

| 页面 | 标记 | 何时消失 |
|---|---|---|
| v7_conversations.html | `.mock-banner` + `#conversations` | 后端实现 `/conversations` 及 `/conversations/:id` |
| v8_analytics.html | `.mock-banner` + `/analytics` 子页 | 后端实现 `/analytics/usage`、`/analytics/costs`、`/analytics/evaluation` |
| v9_system.html `#api-keys`、`#audit`、`#alerts`、`#settings` | 同上 | 后端实现相应模块 |

---

## 设计文档结构

```
docs/design/ui/
├── README.md          ← 本文件
├── DESIGN.md          ← 设计系统（colors、typography、components、layout）
├── SCREENS.md         ← 逐页界面要点
└── tokens.css         ← CSS 自定义属性
```

---

## 参考资料

- PROJECT_SPEC_V3.md §5.5（56 权限编码）§6.8（RBAC 前端）§13.4（UI 原型）
- AGENTS.md 中「原型」章节约定
- app-vue/src/styles/global.css（Vue 侧同类定义，差异见 DESIGN.md §7）