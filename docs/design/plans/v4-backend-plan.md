# V4 智能助手 — 后端模块实现计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 在现有 FastAPI 后端新增 `assistant` 模块，提供会话管理、消息流式对话、模型清单三类 API，支撑 V4 智能助手（裸模型多轮流式对话）。

**Architecture:** 遵循 V3 §4.3 五件套分层（router / service / repository / model / schema）。新增两张 ORM 表 `conversations` / `messages`，复用现有 `models` / `model_providers`。通过 OpenAI SDK（`AsyncOpenAI`）在后端构造兼容客户端，以 SSE 流式返回。权限走 V3 `require_permission`，新增 3 个 `assistant:*` 编码。

**Tech Stack:** FastAPI、SQLAlchemy（`BaseModel`）、Alembic、`openai==1.65.2`（已在 requirements.txt）、SSE（`StreamingResponse` + `text/event-stream`）。

**Spec:** `docs/prd/PROJECT_SPEC_V4.md`（V4 增量 PRD），基线参考 `docs/prd/PROJECT_SPEC_V3.md`（全量说明书，尤其 §4.3 分层、§4.4 核心基类、§4.8 Alembic 迁移、§五 RBAC）。

## Global Constraints

- 后端模块统一五件套目录：`src/modules/assistant/{router,service,repository,model,schema}.py`，路由注册到 `src/main.py`，前缀 `/api/v1/assistant`。
- ORM 模型继承 `src/core/base_model.py:BaseModel`（自带 `id` BigInteger PK + `created_at` + `updated_at`）。
- 业务异常统一用 `src/core/exceptions.py:BizException(code, message)`，HTTP 仍 200，body 带 `code`。
- 权限校验用 `src/core/deps.py:require_permission(code)` 依赖工厂，校验失败抛 `BizException(403)`。
- 分页参数走 `PageParams`（`page`/`page_size`/`keyword`），返回 `PageResult[T]`，默认 `page_size=20`。
- Alembic 迁移目录 `alembic/versions/`，新版文件名 `xxxx_add_assistant_tables.py`。
- OpenAI SDK 仅运行在后端，前端永不直连供应商；API Key 不出服务端。
- 上游调用超时常量 60s。
- 数据归属约束：会话与消息按 `user_id` 过滤，跨用户访问返回 `BizException(code=404)`。
- 上下文截断常量：最近 20 条消息（本期不做 token 预算）。
- 演示用 API Key 不得提交入库，`init_data` 用占位符。

## Review Focus

1. **跨用户访问他人会话**：用户 B 拿用户 A 的 `conversation_id` 调任意端点 → 期望 `code=404`，不是 200 也不是 403（避免泄露存在性）。Task 4 的归属校验测试必须覆盖。
2. **viewer 越权发消息**：viewer 调 `POST /assistant/conversations/{id}/messages` → 期望 `code=403`。Task 2 的权限矩阵测试必须覆盖。
3. **SSE 客户端中断（AbortController）**：前端中断 fetch → 后端感知断连，取消上游 SDK 流，assistant 消息保留已生成内容、状态 `partial`。Task 6 的中断测试必须覆盖。
4. **上游 Key 无效 / 限流 / 超时**：SSE 出 `error` 事件，消息 `status=failed`，HTTP 仍 200。Task 6 的异常路径测试必须覆盖。
5. **模型不可用创建会话**：`models.status != 'available'` 或 provider `status='error'` → `BizException(code=400, message="模型不可用或已停用")`。Task 4 的创建校验测试必须覆盖。

---

## File Structure

- Create: `src/modules/assistant/__init__.py`
- Create: `src/modules/assistant/model.py` — `Conversation` / `Message` ORM 模型
- Create: `src/modules/assistant/schema.py` — Pydantic 入参 / 出参 schema
- Create: `src/modules/assistant/repository.py` — `ConversationRepository` / `MessageRepository`
- Create: `src/modules/assistant/service.py` — 会话 CRUD + 流式对话编排 + 模型清单
- Create: `src/modules/assistant/router.py` — 7 个端点，挂 `require_permission`
- Modify: `src/main.py` — 注册 `assistant.router`，前缀 `/api/v1/assistant`
- Create: `alembic/versions/<timestamp>_add_assistant_tables.py` — 两表迁移
- Modify: 数据库初始化脚本（`init_data.py` 或等价） — 注册 3 个新权限编码 + 预置角色授予 + 演示会话
- Test: `tests/modules/assistant/test_conversation_api.py`
- Test: `tests/modules/assistant/test_message_stream.py`
- Test: `tests/modules/assistant/test_models_api.py`
- Test: `tests/modules/assistant/test_permission.rbac.py`

---

### Task 1: ORM 模型 + Alembic 迁移（conversations / messages）

**Files:**
- Create: `src/modules/assistant/model.py`
- Create: `alembic/versions/<timestamp>_add_assistant_tables.py`
- Modify: `src/modules/assistant/__init__.py`（空占位）
- Test: `tests/modules/assistant/test_model.py`

**Interfaces:**
- Consumes: `src/core/base_model.py:BaseModel`
- Produces: `Conversation`（表 `conversations`，字段见 V4 §4.1）、`Message`（表 `messages`，字段见 V4 §4.1）

- [ ] **Step 1: 写失败测试 — Conversation / Message 字段与关系**

```python
def test_conversation_model_fields():
    c = Conversation(user_id=1, model_id=2, title="t", system_prompt="s")
    assert c.user_id == 1 and c.model_id == 2
    assert c.title == "t" and c.system_prompt == "s"

def test_message_model_fields_and_cascade():
    m = Message(conversation_id=1, role="user", content="hi", status="completed")
    assert m.role == "user" and m.status == "completed"
    # 级联删除由 relationship + FK ON DELETE CASCADE 保证
```

- [ ] **Step 2: 跑测试确认失败**

Run: `pytest tests/modules/assistant/test_model.py -v`
Expected: FAIL with ImportError / 模型未定义

- [ ] **Step 3: 在 `src/modules/assistant/model.py` 实现 `Conversation` 与 `Message`**

字段按 V4 §4.1 表格逐字对照：`Conversation(id, user_id, model_id, title String(200), system_prompt Text nullable, created_at, updated_at)`；`Message(id, conversation_id, role String(20), content Text, status String(20), prompt_tokens Integer nullable, completion_tokens Integer nullable, created_at, updated_at)`。`Conversation.messages` relationship 配 `cascade="all, delete-orphan"`，FK `messages.conversation_id` 带 `ondelete="CASCADE"`。

- [ ] **Step 4: 跑测试确认通过**

Run: `pytest tests/modules/assistant/test_model.py -v`
Expected: PASS

- [ ] **Step 5: 生成 Alembic 迁移并验证**

Run: `alembic revision --autogenerate -m "add assistant tables"` → 生成 `alembic/versions/<timestamp>_add_assistant_tables.py`
Run: `alembic upgrade head`
Expected: 两张表在数据库中创建，列与模型一致。

- [ ] **Step 6: 提交**

```bash
git add src/modules/assistant/model.py src/modules/assistant/__init__.py alembic/versions/<timestamp>_add_assistant_tables.py tests/modules/assistant/test_model.py
git commit -m "feat(assistant): ORM models + Alembic migration for conversations/messages"
```

---

### Task 2: 权限编码注册 + 预置角色授予

**Files:**
- Modify: `init_data.py`（或等价数据库初始化脚本）
- Test: `tests/modules/assistant/test_permission.rbac.py`

**Interfaces:**
- Consumes: 现有权限注册机制（`permissions` 表 + `role_permissions` 关联表）
- Produces: 3 个新编码 `assistant:chat` / `assistant:conversation:read` / `assistant:conversation:delete`；admin/operator 全 3 项，viewer 仅 `assistant:conversation:read`。权限编码总数 56 → 59。

- [ ] **Step 1: 写失败测试 — 新编码与角色授予**

```python
def test_assistant_permissions_registered():
    perms = get_all_permissions()  # 走测试 fixtures
    codes = {p.code for p in perms}
    assert "assistant:chat" in codes
    assert "assistant:conversation:read" in codes
    assert "assistant:conversation:delete" in codes
    assert len(perms) == 59

def test_role_grants():
    assert has_permission("admin", "assistant:chat")
    assert has_permission("operator", "assistant:chat")
    assert not has_permission("viewer", "assistant:chat")
    assert has_permission("viewer", "assistant:conversation:read")
```

- [ ] **Step 2: 跑测试确认失败**

Run: `pytest tests/modules/assistant/test_permission.rbac.py -v`
Expected: FAIL（编码未注册、总数非 59）

- [ ] **Step 3: 在 `init_data.py` 追加 3 个编码 + 角色授予**

按 V4 §3.1 / §3.2 表格逐字追加：3 条 `permissions` 记录；admin/operator 各授 3 项，viewer 授 `assistant:conversation:read` 一项。

- [ ] **Step 4: 跑测试确认通过**

Run: `pytest tests/modules/assistant/test_permission.rbac.py -v`
Expected: PASS，总数 59

- [ ] **Step 5: 提交**

```bash
git add init_data.py tests/modules/assistant/test_permission.rbac.py
git commit -m "feat(assistant): register assistant:* permission codes (56->59)"
```

---

### Task 3: Schema + Repository（会话与消息）

**Files:**
- Create: `src/modules/assistant/schema.py`
- Create: `src/modules/assistant/repository.py`
- Test: `tests/modules/assistant/test_repository.py`

**Interfaces:**
- Consumes: `BaseRepository[T]`（`src/core/base_repository.py`）、Task 1 的 `Conversation` / `Message`
- Produces:
  - `ConversationCreate(model_id: int, title: str | None, system_prompt: str | None)`
  - `ConversationUpdate(title: str)`
  - `ConversationOut(id, user_id, model_id, title, system_prompt, created_at, updated_at)`
  - `MessageOut(id, conversation_id, role, content, status, prompt_tokens, completion_tokens, created_at, updated_at)`
  - `ConversationRepository.list_by_user(user_id, page, page_size) -> PageResult[Conversation]`
  - `ConversationRepository.get_owned(id, user_id) -> Conversation | None`（归属过滤）
  - `MessageRepository.list_by_conversation(conversation_id, page, page_size) -> PageResult[Message]`

- [ ] **Step 1: 写失败测试 — repository 归属过滤与分页**

```python
def test_list_by_user_only_own():
    # 用户 1 的会话不出现在用户 2 的列表里
    page2 = conv_repo.list_by_user(user_id=2, page=1, page_size=10)
    assert all(c.user_id == 2 for c in page2.items)

def test_get_owned_returns_none_for_other_user():
    c = conv_repo.create(user_id=1, model_id=1, title="x")
    assert conv_repo.get_owned(c.id, user_id=1) is not None
    assert conv_repo.get_owned(c.id, user_id=2) is None
```

- [ ] **Step 2: 跑测试确认失败**

Run: `pytest tests/modules/assistant/test_repository.py -v`
Expected: FAIL（repository 未实现）

- [ ] **Step 3: 实现 schema 与 repository**

`schema.py` 按 Produces 列表定义 Pydantic 类。`repository.py`：`ConversationRepository(BaseRepository[Conversation])` 增 `list_by_user`（过滤 `user_id` + `get_page`）与 `get_owned`（`id` + `user_id` 双过滤）；`MessageRepository(BaseRepository[Message])` 增 `list_by_conversation`。

- [ ] **Step 4: 跑测试确认通过**

Run: `pytest tests/modules/assistant/test_repository.py -v`
Expected: PASS

- [ ] **Step 5: 提交**

```bash
git add src/modules/assistant/schema.py src/modules/assistant/repository.py tests/modules/assistant/test_repository.py
git commit -m "feat(assistant): schemas + repositories with ownership filter"
```

---

### Task 4: 会话管理 API（5 端点）+ 模型清单 API（1 端点）

**Files:**
- Create: `src/modules/assistant/service.py`（会话 CRUD + 模型清单部分）
- Create: `src/modules/assistant/router.py`（会话 + 模型清单端点）
- Modify: `src/main.py`（注册 router）
- Test: `tests/modules/assistant/test_conversation_api.py`

**Interfaces:**
- Consumes: Task 3 的 repository / schema；`require_permission`；现有 `models` / `model_providers` 查询
- Produces:
  - `POST /api/v1/assistant/conversations` — `require_permission("assistant:chat")`，创建会话，校验模型可用性
  - `GET /api/v1/assistant/conversations` — `require_permission("assistant:conversation:read")`，分页列表（仅本人）
  - `GET /api/v1/assistant/conversations/{id}` — `require_permission("assistant:conversation:read")`，详情 + 近 20 条 messages
  - `PATCH /api/v1/assistant/conversations/{id}` — `require_permission("assistant:chat")`，仅改 title
  - `DELETE /api/v1/assistant/conversations/{id}` — `require_permission("assistant:conversation:delete")`，级联删消息
  - `GET /api/v1/assistant/models` — `require_permission("assistant:chat")`，返回 `status='available'` 且 provider `status != 'error'` 的模型

- [ ] **Step 1: 写失败测试 — 创建 / 列表 / 详情 / 更新 / 删除 / 模型清单 + 归属与权限**

覆盖 Review Focus #2（viewer 越权 403）与 #5（模型不可用 400）：
```python
def test_viewer_cannot_create_conversation(viewer_client):
    r = viewer_client.post("/api/v1/assistant/conversations", json={"model_id":1})
    assert r.json()["code"] == 403

def test_create_with_unavailable_model(admin_client):
    # 预置一个 status=unavailable 的模型
    r = admin_client.post("/api/v1/assistant/conversations", json={"model_id": bad_model_id})
    assert r.json()["code"] == 400 and "模型不可用" in r.json()["message"]

def test_cross_user_access_404(user_a_client, conversation_of_b):
    r = user_a_client.get(f"/api/v1/assistant/conversations/{conversation_of_b}")
    assert r.json()["code"] == 404

def test_list_returns_only_own(admin_client):
    r = admin_client.get("/api/v1/assistant/conversations")
    assert all(c["user_id"] == admin_user_id for c in r.json()["data"]["items"])

def test_delete_cascades_messages(admin_client, conv_with_messages):
    admin_client.delete(f"/api/v1/assistant/conversations/{conv_with_messages}")
    # 消息一并消失
    assert msg_repo.list_by_conversation(conv_with_messages, 1, 10).items == []

def test_models_endpoint_only_available(admin_client):
    r = admin_client.get("/api/v1/assistant/models")
    assert all(m["status"] == "available" for m in r.json()["data"]["items"])
```

- [ ] **Step 2: 跑测试确认失败**

Run: `pytest tests/modules/assistant/test_conversation_api.py -v`
Expected: FAIL（端点未实现）

- [ ] **Step 3: 实现 service + router**

`service.py`：`create_conversation`（校验模型 `status='available'` 且 provider `status != 'error'`，否则 `BizException(400, "模型不可用或已停用")`）、`list_conversations`、`get_conversation_detail`（含近 20 条 messages）、`update_conversation`（仅 title）、`delete_conversation`（级联）、`list_available_models`。所有读取/改动按 `current_user.id` 过滤，跨用户 `BizException(404)`。`router.py` 挂对应 `require_permission`。`src/main.py` 注册 `assistant.router` 前缀 `/api/v1/assistant`。

- [ ] **Step 4: 跑测试确认通过**

Run: `pytest tests/modules/assistant/test_conversation_api.py -v`
Expected: PASS

- [ ] **Step 5: 提交**

```bash
git add src/modules/assistant/service.py src/modules/assistant/router.py src/main.py tests/modules/assistant/test_conversation_api.py
git commit -m "feat(assistant): conversation CRUD + model list endpoints"
```

---

### Task 5: 演示数据（init_data 增项）

**Files:**
- Modify: `init_data.py`
- Test: `tests/modules/assistant/test_demo_data.py`

**Interfaces:**
- Consumes: Task 1 模型、Task 2 权限
- Produces: DeepSeek provider（占位 Key）+ `deepseek-chat` 模型（`status=available`）+ admin/operator 各 1–2 条演示会话（含若干消息）

- [ ] **Step 1: 写失败测试 — 演示数据存在**

```python
def test_deepseek_provider_and_model_seeded():
    p = provider_repo.get_by_field("model_id", "deepseek-chat")  # 或等价查询
    assert p is not None and p.endpoint.startswith("https://api.deepseek.com")
    m = model_repo.get_by_field("model_id", "deepseek-chat")
    assert m.status == "available"

def test_admin_has_demo_conversations():
    convs = conv_repo.list_by_user(user_id=admin_id, page=1, page_size=10)
    assert len(convs.items) >= 1
```

- [ ] **Step 2: 跑测试确认失败**

Run: `pytest tests/modules/assistant/test_demo_data.py -v`
Expected: FAIL

- [ ] **Step 3: 在 `init_data.py` 追加演示数据**

按 V4 §十 表格：provider DeepSeek（`type=openai`、`endpoint=https://api.deepseek.com/v1`、`api_key=<占位符>`）、model `deepseek-chat`（`status=available`）；admin/operator 各 1–2 条会话 + 若干消息；viewer 无会话。Key 占位符不得为真实 Key。

- [ ] **Step 4: 跑测试确认通过**

Run: `pytest tests/modules/assistant/test_demo_data.py -v`
Expected: PASS

- [ ] **Step 5: 提交**

```bash
git add init_data.py tests/modules/assistant/test_demo_data.py
git commit -m "feat(assistant): seed DeepSeek provider + demo conversations"
```

---

### Task 6: 流式对话端点（SSE）+ 中断与异常处理

**Files:**
- Modify: `src/modules/assistant/service.py`（增 `stream_message`）
- Modify: `src/modules/assistant/router.py`（增 `POST /conversations/{id}/messages`）
- Test: `tests/modules/assistant/test_message_stream.py`

**Interfaces:**
- Consumes: Task 3/4 的 repository / service；`openai==1.65.2` 的 `AsyncOpenAI`；会话历史（最近 20 条）
- Produces:
  - `POST /api/v1/assistant/conversations/{id}/messages` — `require_permission("assistant:chat")` + 归属校验，Body `{content: str}`，Response `text/event-stream`
  - SSE 事件：`data: {"type":"delta","content":"..."}` / `data: {"type":"done","message_id":N,"usage":{...}}` / `data: {"type":"error","message":"..."}`
  - 消息生命周期：发送即建 user 消息 + assistant 消息（`streaming`）；正常 → `completed`；上游失败 → `failed`；中断/断连 → `partial`（保留已生成内容）

- [ ] **Step 1: 写失败测试 — 流式正常 / 上游失败 / 中断**

覆盖 Review Focus #3（中断 partial）与 #4（上游失败 failed）：
```python
def test_stream_normal(mock_openai_success):
    # 预置 mock 上游返回两个 chunk + usage
    events = collect_sse(client.post(f"/api/v1/assistant/conversations/{cid}/messages", json={"content":"hi"}))
    assert any(e["type"]=="delta" for e in events)
    assert events[-1]["type"]=="done" and "usage" in events[-1]
    msg = msg_repo.get_by_id(assistant_msg_id)
    assert msg.status == "completed"

def test_stream_upstream_failure(mock_openai_error):
    events = collect_sse(client.post(...))
    assert events[-1]["type"]=="error"
    msg = msg_repo.get_last_assistant(cid)
    assert msg.status == "failed"

def test_stream_client_abort(mock_openai_partial):
    # 模拟客户端中断：下游连接断开
    # 后端感知后取消上游流
    msg = msg_repo.get_last_assistant(cid)
    assert msg.status == "partial"
    assert msg.content  # 已生成内容保留
```

- [ ] **Step 2: 跑测试确认失败**

Run: `pytest tests/modules/assistant/test_message_stream.py -v`
Expected: FAIL（端点未实现）

- [ ] **Step 3: 实现 `stream_message` 与端点**

`service.py:stream_message`：创建 user 消息 + assistant 消息（`streaming`）→ 取会话最近 20 条 + `system_prompt` 组装 messages → 取 `conversation.model_id` 关联 provider → 构造 `AsyncOpenAI(base_url=provider.endpoint, api_key=provider.api_key)` → `chat.completions.create(model=model.model_id, messages=..., stream=True, stream_options={"include_usage": True})`（超时 60s）→ 逐 chunk yield `delta` 事件 → 正常结束 yield `done`（含 usage）+ 更新 `completed`；`except` 上游异常 yield `error` + `failed`；`GeneratorExit` / 客户端断连 → 取消上游流 + `partial`。`router.py` 用 `StreamingResponse(generator, media_type="text/event-stream")`。

- [ ] **Step 4: 跑测试确认通过**

Run: `pytest tests/modules/assistant/test_message_stream.py -v`
Expected: PASS

- [ ] **Step 5: 提交**

```bash
git add src/modules/assistant/service.py src/modules/assistant/router.py tests/modules/assistant/test_message_stream.py
git commit -m "feat(assistant): SSE streaming chat with abort/partial/failed handling"
```

---

### Task 7: 回归验证

**Files:**
- Test: `tests/test_regression_v4.py`（聚合验收清单）

**Interfaces:**
- Consumes: 全部前序任务

- [ ] **Step 1: 写验收清单测试（V4 §十一）**

覆盖：权限总数 59、viewer 403、跨用户 404、上游失败 failed、刷新后历史在、删除级联、Mock 不破、`pytest` 全绿。

- [ ] **Step 2: 跑全量测试**

Run: `pytest -v`
Expected: PASS（含既有用例不破）

- [ ] **Step 3: 提交**

```bash
git add tests/test_regression_v4.py
git commit -m "test(assistant): V4 acceptance regression suite"
```
