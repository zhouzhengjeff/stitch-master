# 界面实现边界 — 融创Agent平台 UI 原型

> 此文档是设计系统收敛的**验收清单**。前端实现时，请逐项核对实际样式是否与此表一致；若代码侧改动，需同步更新此文件。

## 1. 布局尺寸

| 项目 | 值 | 来源 | 落地 token |
|---|---|---|---|
| 侧栏宽度 | 240px | AGENTS.md | `--rc-sidebar-w` |
| 内容区内距 | 28px | AGENTS.md | `--rc-content-pad` |
| 页头高度 | 60px | AGENTS.md | `--rc-header-h` |
| 卡片圆角 | 12px | v1-v9 `.card` | `--rc-radius-lg` |
| 表单控件高 | 38px | AGENTS.md | `--rc-control-h` |
| 登录卡高 | 40px | v0_login | `--rc-control-h-login` |
| 抽屉宽度 | 520/560/600/640px | SCREENS.md | `--rc-drawer-w-*` |
| 弹窗最大宽 | 480px | v2_agents 弹窗 | `--rc-modal-max-w` |

## 2. 卡片 & 层次

```css
.card {
  background: var(--rc-surface);     /* #FFFFFF */
  border: 1px solid var(--rc-border); /* #E8ECF1 */
  border-radius: var(--rc-radius-lg); /* 12px */
  box-shadow: var(--rc-shadow-none);   /* 关键：必须是 none */
}
.card:hover {
  box-shadow: var(--rc-shadow-card-hover); /* 0 6px 18px rgba(239,164,127,.18) */
}
```

## 3. 阴影策略

| 组件 | shadow | 说明 |
|---|---|---|
| 卡片 | `--rc-shadow-none` | 默认无阴影 |
| 抽屉 | `--rc-shadow-drawer` | 从右滑出 |
| 登录卡 | `--rc-shadow-login` | 分屏右侧 |
| 弹窗 | `--rc-shadow-modal` | `0 24px 60px rgba(20,30,40,.3)` |
| Toast | `--rc-shadow-toast` | `0 8px 24px rgba(20,30,40,.25)` |
| 索引卡 hover | `--rc-shadow-card-hover` | 放大 2px + 阴影 |
| 按钮 primary hover | `--rc-shadow-btn-hover` | `0 4px 14px rgba(230,126,34,.35)` |

> 已核实（owner 裁定 2026-12-25）：Vue 侧 `.modal-box` 12px 归 `--rc-radius-lg`，`.login-card` 14px 归 `--rc-radius-xl`，与 token 刻度一致，无冲突（code 工作区 `global.css` 第 374 / 406 行）。

## 4. 焦点状态

```css
.rc-input:focus,
.field input:focus,
.field textarea:focus {
  border-color: var(--rc-accent);       /* #EFA47F */
  box-shadow: 0 0 0 3px var(--rc-accent-focus); /* rgba(239,164,127,.15) */
}
```

## 5. 权限控制

- 所有按钮：`class="perm-btn" data-perm="xxx"`
- 权限徽章：`<span class="perm-tag">🔒 xxx</span>`
- 字体：等宽 `var(--rc-font-mono)`（Consolas）
- 无权限：**隐藏**（`v-perm` 指令 `removeChild`），**不要 disabled**

## 6. Mock 标识

| 页面 | 标记 | 何时消失 |
|---|---|---|
| v7_conversations.html | `.mock-banner` + `#conversations` | 后端实现 `/conversations` |
| v8_analytics.html | `.mock-banner` + `#analytics` | 后端实现 `/analytics/*` |
| v9_system.html #api-keys | `badge-draft` | 后端实现 |
| v9_system.html #audit | `badge-draft` | 后端实现 |
| v9_system.html #alerts | `badge-draft` | 后端实现 |
| v9_system.html #settings | `badge-draft` | 后端实现 |

## 7. 关键数字同步点

> 这几处**必须改动同步**：

- 76 条后端路由 → 若新增/删减，index.html 必须同步
- 56 个权限编码 → 若变更，v9_system.html 权限矩阵、DESIGN.md §8 组件清单、README.md 权限表都要改
- operator 44 个权限 / viewer 12 个权限 → init_data.py 预置映射、v9 角色卡显示

## 8. 前缀收敛

**最终**：`--rc-*` 为唯一 token 前缀（owner 裁定 2026-12-25）。

global.css 收敛动作：**全改为 `--rc-*`（方案①直接改名引用，不加映射层）**。