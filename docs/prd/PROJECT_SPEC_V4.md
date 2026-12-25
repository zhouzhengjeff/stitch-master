# 融创Agent平台 — 智能助手功能需求说明书（V4）

> 版本：V4.0  
> 日期：2026-12-25  
> 整合来源：`docs/prd/PROJECT_SPEC_V3.md`（全量基线）  
> 本文档为**增量需求基线**：聚焦智能助手功能，对 V3 架构、接口契约、RBAC 体系无改变，仅新增模块与 API，遵循 V3 §八“开发约定”。

---

## 一、目标概述

**智能助手** = 基于「裸模型对话」的多轮对话入口。用户在平台已配置的模型供应商中任选一款模型进行文本对话，后端使用 OpenAI SDK（兼容接口即可），以 SSE 形式流式返回。此时不涉及 Agent/Prompt/RAG/工具编排。

---

## 二、关键概念

| 术语 | 定义 |
|------|------|
| 智能助手 | 基于「裸模型对话」的多轮流式对话入口：用户直接选用一个已配置模型对话，不经过 Agent 运行时。 |
| 会话 | 与用户身份绑定的对话上下文，创建时绑定单个模型；会话内不可换模型，换模型 = 新会话。 |
| 消息 | 会话内的单条对话记录，分为 `user` / `assistant` 两类。 |
| 裸模型对话 | 直接调用某个已配置模型补全回复，无 Prompt 版本组装、无工具调用、无 RAG 注入。 |

> **命名裁定**：本功能的「智能助手」（裸模型对话）与 V3 §11.2 预留的「Agent 运行时」（与已发布 Agent 对话，含 Prompt 组装 / 工具调用 / RAG 注入）是**两个不同概念**。§11.2 能力继续推迟，且**不受**本期 `assistant:*` 编码覆盖；将来实现时应另立名称「Agent 对话运行时」。详见 `docs/GLOSSARY.md` 与 `docs/adr/0001-assistant-model-chat-not-agent-runtime.md`。

---

## 三、权限体系

### 3.1 新增权限编码（V4 增量）

| 编码 | 说明 |
|------|------|
| `assistant:chat` | 发起对话、发送消息、获取流式回复。 |
| `assistant:conversation:read` | 查看自己会话列表、消息详情。 |
| `assistant:conversation:delete` | 删除自己创建的会话。 |

### 3.2 预置角色授予（增量）

| 角色 |授予的新增权限|
|---|---|
| admin | 全部 3 项 |
| operator | 全部 3 项 |
| viewer | `assistant:conversation:read`（只读访客可浏览会话，不可发起对话） |

> V4 完成后，总权限编码数从 56 增至 **59**。

### 3.3 接口-权限映射（新增）

| 方法 | 路径 | 权限编码 |
|---|---|---|
| POST | `/api/v1/assistant/conversations` | `assistant:chat` |
| GET | `/api/v1/assistant/conversations` | `assistant:conversation:read` |
| GET | `/api/v1/assistant/conversations/{id}` | `assistant:conversation:read` |
| PATCH | `/api/v1/assistant/conversations/{id}` | `assistant:chat` |
| DELETE | `/api/v1/assistant/conversations/{id}` | `assistant:conversation:delete` |
| POST | `/api/v1/assistant/conversations/{id}/messages` | `assistant:chat` |
| GET | `/api/v1/assistant/models` | `assistant:chat` |

> 数据归属约束：会话与消息**仅本人可见/可改**（按 `user_id` 过滤），跨用户访问返回 `BizException(code=404)`。这是按资源归属的隔离，与 V3 §11.1 N2「角色级数据权限隔离推迟」不冲突。

---

## 四、数据模型

### 4.1 新增 ORM 表

#### conversations

| 字段 | 类型 | 说明 |
|---|---|---|
| id | BigInteger (PK) | 主键 |
| user_id | BigInteger | 所属用户（FK users.id） |
| model_id | BigInteger | 所用模型（FK models.id，会话级绑定） |
| title | String(200) | 会话标题，缺省取首条用户消息前 30 字符，可改名 |
| system_prompt | Text (nullable) | 该会话专属系统提示词，作为首条 system 消息 |
| created_at/updated_at | DATETIME | 自动维护 |

#### messages

| 字段 | 类型 | 说明 |
|---|---|---|
| id | BigInteger (PK) | 主键 |
| conversation_id | BigInteger | 所属会话（FK conversations.id，级联删除） |
| role | String(20) | `user` / `assistant` |
| content | Text | 消息正文 |
| status | String(20) | `streaming` / `completed` / `failed` / `partial`（仅 assistant 消息使用流式状态） |
| prompt_tokens | Integer (nullable) | 上游 usage.prompt_tokens（供应商未返回时为空） |
| completion_tokens | Integer (nullable) | 上游 usage.completion_tokens |
| created_at/updated_at | DATETIME | 自动维护 |

> 两表均继承 V3 `BaseModel`（`id` + `created_at` + `updated_at`），Alembic 新增迁移版本号 `xxxx_add_assistant_tables.py`。

### 4.2 现有表复用

- `models`：用 `status='available'` 过滤可对话模型；
- `model_providers`：调用时读取 `endpoint` + `api_key` + `type` 构造 OpenAI 兼容客户端。

---

## 五、接口契约

### 5.1 会话管理

```
POST   /api/v1/assistant/conversations
Body: { title?: string, model_id: number, system_prompt?: string }
Response: { id, user_id, model_id, title, system_prompt, created_at, ... }

GET    /api/v1/assistant/conversations
Response: { items: [conversation], total, page, page_size }

GET    /api/v1/assistant/conversations/{id}
Response: conversation 详情 + 近 20 条 messages 分页

PATCH  /api/v1/assistant/conversations/{id}
Body: { title?: string }
Response: 更新后的 conversation

DELETE /api/v1/assistant/conversations/{id}
Response: code=200
```

### 5.2 消息 & 流式对话

```
POST   /api/v1/assistant/conversations/{id}/messages
Body: { content: string }
Response: SSE 流（`text/event-stream`）

Event 形式：
  data: {"type":"delta","content":"..."}
  data: {"type":"done","message_id":123,"usage":{"prompt_tokens":100,"completion_tokens":200}}
  data: {"type":"error","message":"供应商调用失败"}
```

**上下文组装**（后端负责）：调用前从库中取该会话历史，按**最近 N 条消息截断**（本期常量取 20，不做 token 预算估算，具体值留给实现者调校），若有 `system_prompt` 则作为首条 system 消息；随后发起上游流式调用。流式请求需带 `stream_options={"include_usage": true}` 以获取 usage；个别供应商不支持时 usage 记空。

**消息生命周期**：发送时即创建 user 消息与 assistant 消息（`status=streaming`）；流正常结束 → `completed`；上游失败 → `failed`；用户中断或断连 → 保留已生成内容，状态 `partial`。

> 前端用 `fetch()` + `ReadableStream` 读取 SSE，请求头带 `Authorization: Bearer <token>`。不可用 `EventSource`（无法携带自定义鉴权头）。用户点击「停止」用 `AbortController` 中断 fetch，后端感知断连后取消上游 SDK 流。

### 5.3 模型清单

```
GET  /api/v1/assistant/models
Response: { items: [{ id, name, model_id, provider_id, status }], ... }
```

语义：`models` 表中 `status='available'` 且其 provider `status != 'error'` 的模型。实现可直接复用 `GET /api/v1/models` 加过滤；独立路径是为让前端不必持有 `model:read` 编码。

---

## 六、调用时序

```
前端 POST 消息 → require_permission("assistant:chat") + 归属校验 →
落库 user 消息 + assistant 消息(streaming) → 取会话历史(最近 20 条) →
取 conversation.model_id → 关联 provider →
OpenAI SDK（AsyncOpenAI(base_url=provider.endpoint, api_key=provider.api_key)）
→ chat.completions.create(model=model.model_id, messages=..., stream=True,
    stream_options={"include_usage": true})
→ 逐 chunk 写 SSE delta 事件 → done 事件（含 usage）→ 更新消息 completed
```

约束：

- OpenAI SDK **只运行在后端**，前端永不直连模型供应商（API Key 不出服务端）；
- 假定所有已录入供应商均为 OpenAI 兼容接口（DeepSeek、SiliconFlow、DashScope 兼容模式等），按 provider 记录动态构造客户端；
- 上游调用超时常量 60s。

### 6.1 上游异常

- **Key 失效/限流/超时（60s）**：写入 `error` 事件，assistant 消息 status=`failed`，HTTP 状态仍 200（沿用 BizException 约定）；
- **模型不可用**：创建会话时 `BizException(code=400, message="模型不可用或已停用")`——模型不存在、`models.status != 'available'` 或其 provider `status = 'error'` 时拒绝；
- **SSE 客户端中断**：后端取消上游 SDK 流，保留已生成内容，消息状态 `partial`。

---

## 七、前端交互

### 7.1 路由

新增单页：`/assistant` → `AssistantPage`

### 7.2 侧边栏菜单（V4 增项）

| 菜单 | 权限 |
|---|---|
| 智能助手 `/assistant` | `assistant:chat` |

> 位置：置于「工具管理」之后，排在「对话日志」之前。

### 7.3 页面结构

左侧：会话列表（新建 + 模型下拉选），显示最近 10 条；  
右侧：聊天窗，支持多轮消息，输入框带「停止」按钮，SSE 流式渲染。

### 7.4 Mock 模式

`VITE_USE_MOCK=true` 时：

- 新增 `app/src/services/assistant.ts`（Mock/API 切换导出，沿用 §6.4 模式）+ `services/mock/assistant.ts` 演示数据；
- 流式换成逐字（或逐词）吐演示文案，交互形态与真实模式一致；
- 权限行为与现状 Mock 一致：`permissionStore` 返回全部权限，三类账号无差异。

> 现有 `/conversations` Mock 页本期**不改造、不接真实数据**（Q4 裁定：轻量持久化只为后续「对话日志」迭代留地基）。

---

## 八、依赖前置

### 8.1 后端依赖

- **RBAC 已落地**：V4 以「V2 迭代（V3 §五）已完成、`require_permission` 已实现」为前置。实测代码库（`rongchuang-agent-platform` 系列仓库）`src/core/deps.py` 已存在 `require_permission`，该前置已满足；
- **OpenAI SDK**：`requirements.txt` 已包含 `openai==1.65.2`，无需新增依赖；
- **现有 schema 已够用**：实测 `model_providers` 已有 `endpoint`（相当于 base_url）与 `api_key` 字段，`models` 已有 `provider_id` 外键与 `status`（`available/unavailable/rate_limited`）——**不需要**给 provider/model 补列；
- **Alembic 迁移**：本期新增 `conversations` / `messages` 两张表，需要一个新迁移版本。

> 注：实测代码中已存在一个早期实验性质的 `chat` 模块（`/api/v1/chat/stream`，Agent 测试页调用）。V4 的 `assistant` 模块与其关系由实现者裁定：替代收敛或迁移复用，避免两套对话端点并存。

### 8.2 前端依赖

- `app/src/services/assistant.ts` 新增 Mock/API 切换逻辑；
- `app/src/pages/assistant/` 新增 React 组件；
- `app/.env.local` 已设 `VITE_USE_MOCK=false`（连真实后端）。

---

## 九、实现非目标（V4 不做的）

| 编号 | 非目标 | 说明 |
|---|---|---|
| N1 | 多模型对比 | 每场对话锁定单模型 |
| N2 | 工具调用编排 | 本期不引入 |
| N3 | RAG 知识库注入 | 留给后续迭代 |
| N4 | 语音输入/输出 | 纯文本 |
| N5 | 对话链路 Trace | 仅记录 usage token，不做链路追踪 |
| N6 | 会话共享/角色级隔离 | 会话永远仅本人可见，不做跨用户共享 |
| N7 | Agent 运行时（V3 §11.2 形态） | 继续推迟，另立名称与 `agent` 侧编码，不在本期 `assistant:*` 范围内 |
| N8 | 生成参数 UI | temperature/max_tokens 等不做前端可调，走后端常量（留给实现者取值） |

---

## 十、演示数据（init_data.py 增项）

| 类型 | 记录 |
|---|---|
| provider | DeepSeek（`type=openai`、`endpoint=https://api.deepseek.com/v1`、`api_key` 为占位符，真实 Key 由开发者本地填入，**不得提交入库**） |
| model | `deepseek-chat`（`model_id=deepseek-chat`、`status=available`） |
| 演示账号 | admin / operator 各预置 1–2 条演示会话（含若干消息），viewer 无会话 |

> 目的：前端打开 `/assistant` 即可选模型对话联调。演示 Key 无效时，对话应得到 `error` 事件 + `failed` 消息——这本身就是异常路径的验收样例。

---

## 十一、验收清单

- [ ] admin/operator 登录：`/assistant` 菜单可见；新建会话选 DeepSeek 演示模型；发消息后看到逐字流式输出；停止按钮立即终止输出且消息呈 `partial`
- [ ] viewer 登录：`/assistant` 菜单不可见；直接调 `POST /assistant/conversations` 返回 `code=403`
- [ ] 会话仅本人可见：用户 A 的会话 id 被用户 B 访问 → `code=404`
- [ ] 上游 Key 无效：SSE 出 `error` 事件，消息 `status=failed`，页面有错误提示，HTTP 仍 200
- [ ] 刷新页面后历史会话与消息仍在；删除会话后其消息一并消失
- [ ] `GET /auth/permissions` 对三类账号包含 §3.2 的新增编码；权限编码总数 59
- [ ] 现有回归不破：`pytest` 全绿；`/conversations` 旧 Mock 页行为与本期开始前一致
- [ ] Mock 模式（`VITE_USE_MOCK=true`）：`/assistant` 假流式可玩，行为自洽

---

## 十二、变更记录

| 日期 | 文档 | 变更 |
|---|---|---|
| 2026-12-25 | **V4.0（本文件）** | 首次定稿：智能助手（裸模型多轮流式对话）完整需求——会话/消息数据模型、7 条 assistant 路由、3 个权限编码增量（56→59）、SSE 契约与异常约定、前端 `/assistant` 页与 Mock 行为、演示数据与验收清单；经 grill 三轮裁定（A 方案裸对话 MVP、会话级绑定模型、轻量持久化、SSE、仅后端调用 SDK、viewer 只读、增量 PRD） |