# 界面规格 — 融创Agent平台 UI 原型（v0–v9）

配套 `DESIGN.md`（设计系统）与 `tokens.css`（可引用的 token）。本文逐页描述 10 个原型页的**布局、组件、数据列、权限点与交互**，供实现与 Stitch 迭代时对照。所有描述取自 `docs/ui/*.html` 源码。

统一骨架（`v1`–`v9` 相同，逐页复制）：

```
[侧栏 240px 固定]  [#2C3E50]
  品牌区 56px：34×34 暖金渐变方块「融」+ 平台名 15px/600
  导航（可滚动）：主模块 6 项 → 分组「日志与统计」2 项 → 分组「系统管理」7 项
  用户区：36px 圆形渐变头像 + 名字 13px + 角色注 11px #7F9AB8
[内容区 flex:1]
  页头 60px：左标题 20px/600 · 右面包屑 12px
  内容 padding:28px（可滚动）
```

导航 15 项在 9 个业务页里完全一致；「系统管理」7 项均指向 `v9_system.html` 的锚点（无锚点 = 用户节）。

---

## v0 · 登录 `v0_login.html` → `/login`

**布局**：全屏分屏，无侧栏。左 `flex:1.2` 品牌面板，右 `flex:1` 灰底。

| 区块 | 内容 | 样式要点 |
|---|---|---|
| 品牌面板 | 品牌行（40×40 方块 + 22px/600 平台名）· `h1` 32px/600「企业级 AI Agent 全生命周期**管理平台**」（断句用 `#EFA47F`）· 副文案 14px `#BDC3C7` max-width 460px | 背景 `135deg #2C3E50 → #34495E(60%) → #3E5871`，白字，`padding:0 8%` |
| 特性卡 ×4 | Agent 全生命周期 / 知识库 RAG / 模型 & 供应商 / RBAC 权限 | 2×2 grid · `gap:14px` · 半透明白底 `rgba(255,255,255,.06)` + `rgba(255,255,255,.1)` 描边 + `radius:10px` |
| 登录卡 | 标题「欢迎登录」20px/600 + 副标题 13px + 用户名 / 密码 / 验证码 + 登录按钮 + 演示账号说明 | `width:380px · radius:14px · padding:36px 34px · box-shadow:0 8px 30px rgba(44,62,80,.1)` |

**控件**：输入 40px 高（比业务页的 38px 高一档）；验证码行 = 输入 + 110×40 验证码图 + 40×40 刷新按钮。验证码占位用 `repeating-linear-gradient(45deg,#FDF2E9,#FDF2E9 6px,#FBE8D8 6px,#FBE8D8 12px)` + `#F0D9C5` 描边 + Georgia italic 20px `letter-spacing:6px` `#B05C2A`。登录按钮 42px 高、15px/600、暖金→焦糖橙渐变、全宽。

**交互约定**：Enter 提交；演示账号 `admin` / `operator` / `viewer`，密码均 `123456`（对应说明书 §5.7 / §9.6）。后端契约：`GET /api/v1/captcha` → base64 图 + key；`POST /api/v1/auth/login`。

**设计缺口**：无错误态展示区（密码错误、验证码过期的 toast/行内错误未画），实现时需补 `.field .err`（`app-vue/global.css` 已有该规则：12px `#EB5757`）。

---

## v1 · 工作台 `v1_dashboard.html` → `/`

**结构**：4 列 KPI → 2fr:1fr 双栏（调用趋势 / 告警提醒）→ 2fr:1fr 双栏（Agent 排行 / 其余）。`@media(max-width:1200px)` 时双栏塌单列。

| 区块 | 列 / 内容 | 组件 |
|---|---|---|
| KPI ×4 | Agent 总数 128 · 运行中 87 · 7日调用量 14.3k · 成功率 94.2% | `.kpi`：48×48 图标盒（bg1 蓝 / bg2 青 / bg3 黄 / bg4 红）+ 24px/600 值 + 12px 标签 |
| 调用趋势（近 7 日） | 日期 · 调用次数 · 成功率 · 平均延迟 · Token 消耗 | `.card` + `.card-head`（15px/600 标题 + 「查看详情 →」暖金链接）+ 表格；成功率单元格复用 `badge-run` |
| 告警提醒 | 高/中/低三级：Agent 成功率骤降、知识库向量化失败、存储容量预警 | `.alarm-item`：8px 圆点（`#E74C3C`/`#F39C12`/`#3498DB`）+ 13px 标题 + 12px 建议 + 11px 时间 |
| Agent 调用排行 TOP 10 | # · Agent · 类型 · 7日调用 · 成功率 · 状态 | 表格；类型列用 4px 小标签 `#EBF5FB/#3498DB` |

**权限**：本页任意登录用户可见（说明书 §6.8）。
**图表**：`.chart-placeholder`（`#FAFBFC` 底 + `1px dashed #D5DBE3`，220px 高）为占位；接真实图表时按 dataviz 规范换色板。

---

## v2 · Agent 管理 `v2_agents.html` → `/agents`

**工具栏**：搜索（名称/类型/标签，max-width 360px）+ 状态筛选 select（全部/运行中/已停止）+ 主按钮「+ 新建 Agent」内嵌 `🔒 agent:create`。

**表格 9 列**：`#`(48px) · 名称（主名 + 11px `#95A5A6` 描述，两行）· 类型（`type-chat`/`type-code`/`type-rag` 4px 小标签）· 关联模型 · 状态（`badge-run` 运行中 / `badge-stop` 已停止）· 版本（`v2.1.0` + `badge-pub` 已发布 / `badge-draft` 草稿）· 7日调用 · 成功率 · 操作（160px）。

**操作列 6 个 30×30 图标按钮**：👁 详情（无权限）· ✏️ 编辑 `agent:update` · 📋 版本 `agent:version` · 💬 测试 · ⏹️/▶️ 启停 `agent:run` · 🗑 删除 `agent:delete`（`btn-danger` 描边红）。禁用示例：草稿 Agent 的 💬 加 `.disabled`。

**分页**：居中，32×32 按钮，当前页填 `#EFA47F` 白字，尾随「共 42 条」。

**抽屉（520px，四种模式）**

| 模式 | 内容 |
|---|---|
| 详情 | 只读字段：名称 / 类型 / 关联模型 / 状态 / 当前版本 / 创建者·时间 / 更新者·时间；小节「系统提示词」「模型参数」「RAG 检索配置」「已绑定工具」各用 `.json-editor` |
| 编辑 | 名称* · 类型*（Chat/Code/RAG）· 关联模型* · 系统提示词 textarea · 模型参数 JSON · RAG 检索配置 JSON · 绑定工具 JSON（hint：需在工具管理中已注册并启用）· 欢迎语 · 建议问题 JSON 数组；底部 取消 + 保存（`border-top` 分隔） |
| 版本历史 | 3 Tab：版本列表 / 发布新版本 `🔒 agent:publish` / 回滚版本 `🔒 agent:rollback`。列表项 `.version-item`（`#FAFBFC` 底 + `radius:10px`）：版本 13.5px/600 + 当前标记 + 时间·人·变更摘要；右侧「查看详情」+「回滚到此版本」(`btn-danger`)。发布表单：版本号*（语义化 v1.2.0）+ 变更日志。回滚表单：`#FEF9E7` 警告条（`#B05C2A` 标题 + `#8A6D53` 说明）+ 目标版本 select + 回滚原因 |
| 对话调试 | 气泡区（用户 = 暖金底白字 + 4px 右下尾角；AI = `#F0F2F5` 底墨蓝字 + 4px 左下尾角；头像 32px 圆）+ 输入区（textarea 44px + 44×44 渐变发送按钮）+「查看本轮 Trace ▼」（`#EBF5FB/#3498DB` 12px） |

**删除确认弹窗**（480px）：标题「确定删除该 Agent？」+ 后果说明「删除后将同时移除其所有版本历史与配置，该操作不可恢复。」+ 取消 / 删除。
**键盘**：Enter 发送消息（Shift+Enter 换行）；Esc 关抽屉。

---

## v3 · 模型与供应商 `v3_models.html` → `/models`

**页级 Tab**：模型管理 / 供应商管理 `🔒 provider:read`。

**模型表 8 列**：# · 模型名称（+11px 描述）· 供应商 · 模型标识 · 类型（`badge-on` Chat）· 能力（`.capability-tag`：function_calling / streaming / vision / audio，`#EBF5FB/#3498DB` 4px）· 状态（启用 / 禁用）· 操作（✏️ / 🗑 `model:delete`）。

**供应商表 7 列**：# · 供应商名称 · 类型 · Base URL · 模型数 · 状态（正常 / 未配置 Key）· 操作（✏️ / 🔌 测试 `provider:test` / 🗑 `provider:delete`）；未配置 Key 时测试按钮 `.disabled`。

**抽屉 ×2（560px）**：模型 = 名称* / 供应商* / 模型标识* / 类型*（Chat·Embedding·Rerank）/ 能力标签（逗号分隔，hint：仅前端展示）/ 最大上下文（hint：Token 数）/ 支持参数 JSON。供应商 = 名称* / 类型*（OpenAI 兼容·Anthropic 原生·Azure·自定义）/ Base URL* / API Key*（password，hint：保存后仅显示掩码）/ 额外请求头 JSON / 超时（秒，5–300，默认 60）/ 重试次数（0–10，默认 3）。

**两个删除弹窗**文案强调依赖后果：模型 →「关联该模型的 Agent 将无法正常运行」；供应商 →「该供应商下的所有模型将同时被移除」。
**测试结果区** `.test-result`（monospace，max-height 300px）：连接成功 / 延迟 / 可用模型数。

---

## v4 · Prompt 管理 `v4_prompts.html` → `/prompts`

**页级 Tab**：Prompt 列表 / 版本历史 `🔒 prompt:read`。

**列表表 8 列**：# · 名称（+11px 描述）· 标签（多枚 11px 4px 小标签，蓝/青/黄轮换：客服·RAG·代码·Function Calling·SQL·营销·创意·法务）· 变量数 · 当前版本 · 状态（`badge-pub` 已发布 / `badge-draft` 草稿）· 更新时间 · 操作（👁 / ✏️ `prompt:update` / 📋 版本 / 🗑 `prompt:delete`）。筛选 select 含 **归档** 态。

**版本历史表 7 列**：# · Prompt · 版本（`badge-pub` 徽章承载版本号）· 变更人 · 变更时间 · 变更摘要 · 操作（↩️ 回滚 `prompt:rollback`）。注意：Agent 的版本查看单列 `agent:version`，Prompt 共用 `prompt:read`（说明书 §12 第 3 条）。

**抽屉**：详情（只读 + 正文块）/ 编辑（含变量定义）/ 版本（列表 + 发布 `prompt:publish` + 回滚）。

---

## v5 · 知识库（RAG） `v5_knowledge.html` → `/knowledge`

**页级 Tab**（详情内）：文档 / 分段 / 检索测试。**抽屉 600px**。

| 组件 | 样式 |
|---|---|
| 上传区 `.upload-area` | `2px dashed #D5DBE3 · radius:10px · padding:40px 20px`；hover 与 `.drag` 同时转 `#EFA47F` 描边 + `#FEF9E7` 底；36px 图标 + 14px 主文案 + 12px hint |
| 文档条目 `.doc-item` | `#FAFBFC` 底 + `radius:8px` + 36×36 蓝色图标盒（`#EBF5FB/#3498DB`）+ 13.5px/500 名称 + 12px 元信息（大小·时间）+ 状态徽章：完成 `badge-ok` / 待处理 `badge-pending` / 失败 `badge-fail` / 处理中 `badge-proc` |
| 分段条目 `.segment-item` | 头部 = 索引 12px `#95A5A6` + Token 标记（`#EBF5FB/#3498DB` 11px）；正文 12.5px `#5D6D7E` lh 1.7，max-height 120px 可滚 |
| 检索结果 `.retrieval-item` | 分数列 48px 右对齐 600 `#EFA47F` + 12.5px `#5D6D7E` 正文 |

**权限点（13 个）**：`knowledge:read/create/update/delete/config`、`knowledge:document:upload/read/delete/retry`、`knowledge:segment:read/update/delete`、`knowledge:retrieval-test`。viewer 有 `document:read` 与 `segment:read`（说明书 §12 第 11 条补授），否则打开文档 Tab 会 403。

---

## v6 · 工具管理 `v6_tools.html` → `/tools`

**表格 9 列**：# · 名称（`snake_case` 标识 + 11px 中文说明，两行）· 类型（`badge-http` HTTP API / `badge-func` Function / `badge-mcp` MCP）· 描述 · 状态（启用 / 禁用）· 7日调用 · 成功率 · 平均延迟 · 操作（160px）。禁用工具的 🧪 测试按钮加 `.disabled`，启停按钮变 ▶️。

**操作 5 个**：👁 · ✏️ `tool:update` · 🧪 `tool:test` · ⏹️/▶️ `tool:enable` · 🗑 `tool:delete`。

**抽屉**：注册/编辑表单按类型切换字段组（`toggleTypeFields()`）——
- 公共：名称*（唯一标识）· 显示名称 · 类型*（HTTP API / Function / MCP）· 描述
- HTTP API 配置：请求方法 + 超时(秒) 两列（`.field-row`）· 请求地址*（含 `{order_id}` 路径参数示例）· 请求头 JSON（`{{API_KEY}}` 占位）· 参数定义 JSON Schema
- Function 定义：函数名 · 参数 Schema JSON · 返回 Schema JSON
- 测试：参数输入 + `.test-result` 输出块

**删除确认**：「删除后关联该工具的 Agent 将无法调用，请先检查依赖关系。」

---

## v7 · 对话日志 `v7_conversations.html` → `/conversations`

**Mock 横幅置顶**（`.mock-banner`，`#FFF9F4`/`#F5DCC8`/`#8A6D53`，`⚠️` 图标）：后端未实现。

**会话表**：会话 ID · Agent · 用户 · 轮次 · Token · 耗时 · 状态（`badge-end` 已结束 / `badge-active` 进行中 / `badge-error` 异常）· 最后活动时间 · 操作（👁）。

**详情抽屉（640px，全站最宽）**：Tab = 对话记录 / 链路 Trace。
- 对话记录：复用 §4 气泡（`.msg` max-width 90%，`.meta` 11px 展示 Token / 耗时）
- 链路 Trace：`.trace-item`（`#FAFBFC` 底 + monospace 12px）逐段展示 Prompt 组装、工具调用、RAG 检索片段、Token 用量

**权限**：本期不接权限，任意登录用户可见（说明书 §6.8 / §11.1）。
**迭代锚点**：说明书 §11.2 预留 `assistant:chat` / `assistant:manage` 命名空间；届时要加 Trace 的真实数据源（SSE）。

---

## v8 · 数据统计 `v8_analytics.html` → `/analytics`

**Mock 横幅置顶**。**页级 Tab**：用量 / 费用 / 效果评估。

**结构**：`.grid4` KPI ×4（同 v1 四色图标盒）→ `.chart-card`（白卡 + 15px/600 头 + `.chart-placeholder` **280px** 高）→ `.section-grid`（1fr:1fr，`@media(max-width:1000px)` 塌单列）。

**趋势表格**：日期 · 调用 · Token · 费用 · 成功率 · 变化（`badge-up` 红 / `badge-down` 青——注意这里**上涨用红**，因为指标是消耗量；成功率类指标反向，实现时需按指标语义指定徽章，不能机械套用）。

**权限**：本期不接权限。

---

## v9 · 系统管理（RBAC） `v9_system.html` → `/system`

单页六节，用锚点定位：`#accounts`（隐含，顶部角色卡）· `#users` · `#roles` · `#perms` · `#api-keys` · `#audit` · `#alerts` · `#settings`。侧栏 7 项指向本节。

**顶部横幅**：区分「对接真实后端」与「Mock」两类数据来源（用户/角色/权限 = 真实；API Key/审计/告警/系统设置 = Mock）。

| 节 | 组件 | 关键内容 |
|---|---|---|
| 演示角色卡 `.grid3` ×3 | `.role-card`：名 + `tag` 「演示」+ 右上角 20px/600 `#E67E22` 权限计数（后缀 11px「权限」）+ 编码 chips（`#F5F6FA` 底等宽）+ 暖底脚注（`#FEF9E7`/`#B05C2A`）写裁定 | admin 56 · operator 44（不含 `agent:delete`）· viewer 12 |
| 用户管理 `#users` | 搜索（`GET /users/search`）+「+ 新建用户」`system:user:create`；表 8 列：# · 用户名 · 邮箱 · 角色（`badge-pub`/`badge-draft`）· 超管（✔ is_superuser）· 最近登录 · 状态 · 操作（130px：✏️ 个人设置仅需登录 / 🎭 `system:user:assign-role` / 🗑 `system:user:delete`） | admin 行的删除按钮 `.disabled` + 提示「禁止删除自己的账号，后端将以 code=400 拒绝」；脚注说明 `system:user:update` 当前无接口消费 |
| 角色管理 `#roles` | 表 6 列：# · 编码（等宽）· 名称 · 权限数 · 说明 · 操作（✏️ / 🔐 `system:role:assign-permission` / 🗑） | 预置 3 角色 |
| 权限管理 `#perms` | **权限矩阵**（`.matrix`）：权限编码（等宽）· 名称 · admin · operator · viewer 三列居中（✔ `#1ABC9C` / — `#D5DBE3`）；分组行 `#FAFBFC` 跨列：Agent（8）模型（4）供应商（5）Prompt（6）知识库（13）工具（6）系统-用户（5）系统-角色（5）系统-权限（4） | 合计 56 = 业务 42 + 系统 14；脚注记录旧 12 条通配码全部废弃 |
| API Key `#api-keys` | 表：# · 名称 · Key 前缀（等宽 `rc-prod-8f3a…`）· 有效期 · 创建时间 · 状态 · 操作（✏️ / ⛔ 吊销） | `badge-draft`「Mock · 后端未实现」 |
| 审计日志 `#audit` | 时间筛选（近 7 日 / 近 30 日 / 全部）；表：时间 · 操作人 · 动作（权限编码）· 对象 · 结果（`badge-run` 成功 / `badge-draft` 403 拒绝 / `badge-stop` 失败） | 演示含 viewer 被 403 拒绝的一行 |
| 告警规则 `#alerts` | 表：# · 规则名称 · 条件 · 通知渠道（企业微信 / 邮件）· 状态 · 操作（✏️ / ⏹️ 停用 或 ▶️ 启用） | 触发后进 v1「告警提醒」 |
| 系统设置 `#settings` | `.grid2` 六字段：平台名称 · 会话有效期(分钟)（hint：当前硬编码于 jwt_utils）· 登录失败锁定阈值 · 文档上传上限(MB) · 默认分段策略 select · 默认检索参数 select；重置 + 保存设置 | 强调与个人 `/settings` 不同 |

**弹窗**：新建用户（用户名* 2–32 位 · 邮箱* · 初始密码* ≥6 位 bcrypt · 角色 checkbox 列表，hint 区分「创建时分配 = `system:user:create`」与「事后修改 = `PUT /users/{id}/roles` = `system:user:assign-role`」）；分配角色（checkbox 带权限数 56/44/12，hint：权限变更在用户重新登录后生效）。

---

## v10 · 智能助手（V4 增量） `v10_assistant.html` → `/assistant`

**基线**：`docs/prd/PROJECT_SPEC_V4.md` §七（智能助手 = 裸模型多轮流式对话，非 Agent 运行时）。

**Mock 横幅置顶**（`.mock-banner`，沿用 v7/v8 样式）：文案写明当前 `VITE_USE_MOCK=true`，会话历史与流式输出为前端演示数据（逐字吐演示文案）；接真实后端后由 `GET /api/v1/assistant/models` 与 `POST /api/v1/assistant/conversations/{id}/messages`（SSE，`fetch` + `ReadableStream`，**不用 `EventSource`**）接管，并说明演示 Key 无效时应出现 `error` 事件 + `failed` 消息。

**布局**：双栏 `.assistant-layout` = 左 300px 会话卡 + 右弹性聊天卡（各一张 `.rc-card`，无阴影、12px 圆角），取代常规「表格 + 工具栏」范式——本页是**对话工作台**不是列表页。

| 区块 | 内容 | 样式要点 |
|---|---|---|
| 会话列表（左卡） | 卡头「会话」+ 主按钮「+ 新建会话」内嵌 `🔒 assistant:chat`；列表项 = 标题（首条消息前 30 字符，`ellipsis`）+ 模型 chip（冷蓝 `#EBF5FB/#3498DB` 12px 胶囊，等宽 model_id）+ 时间；active 项 `#FDF2E9` 底 + 3px 暖金左缘（页内 inset 阴影，不引入新 token）；hover 显 🗑 删除；卡脚注「显示最近 10 条 · 会话仅本人可见可改」 | 300px 宽 · 12px 圆角 · `#F0F2F5` 行线 |
| 聊天窗（右卡） | 头部 = 会话标题 16px/600 + 模型 chip + ✏️ 重命名 30×30 图标按钮 + 右侧 11px 灰字「模型与会话绑定，会话内不可换模型；换模型请新建会话」 | 14px/20px 头内距 + 发丝线 |
| 消息流 | 复用 §4 气泡（用户 = 暖金底白字 + 4px 右下尾角，AI = `#F0F2F5` 底 + 4px 左下尾角，头像 32px 圆：用户暖金 / AI 冷蓝，max-width 85%）；流式输出中气泡尾部带 2px 暖金闪烁光标（`@keyframes blink`）；assistant 气泡 meta 行：`↑prompt_tokens ↓completion_tokens` 等宽 11px + 状态徽章 | 16px 气泡间距 · `#95A5A6` meta |
| 消息状态徽章 | completed = `badge-completed`（`#E8F8F5/#1ABC9C`）· streaming = 蓝「流式输出中」· partial = `badge-partial`（`#FEF9E7/#F39C12`，附「用户中断」注）· failed = `badge-failed`（`#FADBD8/#E74C3C`，气泡整体转红底白字） | 12px 圆角胶囊，语义色成对 |
| 输入区 | 44px textarea（Enter 发送 / Shift+Enter 换行）+ 44×44 暖金渐变发送按钮；流式输出中发送禁用、出现「⏹ 停止」描边红按钮（描边红而非实心红，`.btn-danger` 变体）；停止后已生成内容保留、消息呈 `partial`；hint 行 11px `#95A5A6` | `#FAFBFC` 底 · 顶部发丝线 |

**弹窗**：
- **新建会话**（480px `.modal-box`）：模型 select*（hint：仅 `status=available` 且供应商无异常的模型；创建后不可更换）+ 会话标题（hint：留空取首条用户消息前 30 字符）+ 系统提示词（可选 textarea，hint：作为首条 system 消息）；底部 取消 + 创建（`🔒 assistant:chat`）。
- **删除确认**（480px）：标题「确定删除该会话？」+ 后果说明「删除后将同时移除该会话的全部消息记录，该操作不可恢复。」+ 取消 + 删除（`🔒 assistant:conversation:delete`，描边红）。

**权限点（3 个新编码，56→59）**：`assistant:chat`（新建会话 / 发消息 / 模型清单）、`assistant:conversation:read`（会话列表 / 详情，viewer 拥有）、`assistant:conversation:delete`（删除）。viewer 视角：菜单「智能助手」不可见（需 `assistant:chat`）；直接调 `POST /assistant/conversations` 返回 `code=403`。

**侧栏增项**：「智能助手」置于「工具管理」之后、「对话日志」（日志与统计分组）之前，图标 ✨；v1–v9 各页侧栏同步插入该入口（AGENTS.md 约定），`index.html` 新增 v10 卡片 + 权限编码数 chip 56→59。

**Mock 演示数据**（对应 V4 §十）：admin 5 条演示会话（`deepseek-chat`）覆盖三态样例——completed（差旅报销多轮）、failed（Key 无效，error 事件 + 错误气泡）、partial（用户中断，SQL 慢查询）、另有 2 条普通 completed；流式回复逐字吐出，交互形态与真实 SSE 一致。

**设计缺口（实现时补）**：多会话并发流式输出（本页假设同时只有一个会话在输出）；消息 Markdown 渲染（原型为纯文本）；系统提示词编辑（创建时可设，会话内无编辑入口——V4 数据模型有 `system_prompt` 列但 §5.1 PATCH 只开放 `title`，保持文档一致）；`usage` 缺省（供应商未返回时 meta 行不显示 token 数）。

---

## 索引页 `index.html`（无路由）

展开格式 HTML（其余 9 页为紧凑格式，沿用各自格式）。`padding:48px 8%`，`h1` 26px + 38px 品牌方块。元信息 chips（`radius:14px`）：React 19 前端 · FastAPI 后端 76 条路由 · RBAC 授权迭代（V2）· 56 个权限编码。**这两个数字与说明书 §5.5/§4.2 联动，改一处须同步**（AGENTS.md 约定）。

卡片 grid 3 列（`gap:16px`）：编号徽章（`#FDF2E9`/`#B05C2A` 4px，文案 `v<N> · /路由`）+ 16px/600 标题 + 12.5px 描述。hover：`#EFA47F` 描边 + `0 6px 18px rgba(239,164,127,.18)` + `translateY(-2px)`——**这是全站唯一的卡片 hover 提升范式**。底部 `.note`（`#FFF9F4`/`#F5DCC8`/`#8A6D53`）解释三档权限视角与 `🔒 perm` 的含义。

---

## 跨页一致性检查清单（实现时逐条核对）

- [ ] 侧栏 15 项导航 + 用户区在 `v1`–`v9` 完全一致（原型是逐页复制，实现时应抽成布局组件）
- [ ] 每页 `.btn`/`.badge`/`.field`/`.drawer`/`.modal` 数值与 `tokens.css` 相同，不出现本地覆盖值
- [ ] 所有需权限的按钮：`class="perm-btn" data-perm="…"`，编码取自 §5.5 的 56 个（`app-vue/src/services/permissions/defs.ts` 为代码侧单一来源）
- [ ] 无权限 = **隐藏**（Vue 用 `v-perm` 指令 removeChild），不是 disabled；`.disabled` 只用于「状态不允许」（如草稿 Agent 的测试按钮）
- [ ] `v7`/`v8` 与 `v9` 的 API Key/审计/告警/系统设置四节保留 `.mock-banner` / `badge-draft` 标记，接上后端后移除
- [ ] 新增页面：同步 `index.html` 卡片 + 各页侧栏链接（AGENTS.md）
- [ ] emoji 图标（📊🤖🧠💬📚🔧💭📈👥🎭🔐🔑📋🚨⚙️）在实现时替换为 `lucide-vue-next` / `lucide-react` 图标，保持 16–22px 与着色盒规则
- [ ] 表格序号列 48px、操作列 110–160px 固定；表头 `white-space:nowrap`
- [ ] 危险操作弹窗必带后果说明文案
