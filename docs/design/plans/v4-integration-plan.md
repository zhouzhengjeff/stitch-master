# V4 智能助手 — 前后端集成与验收计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 将后端 `assistant` 模块与前端 `/assistant` 页面端到端打通，覆盖 V4 §十一验收清单全部场景，产出可演示的智能助手功能。

**Architecture:** 后端跑 FastAPI（`/api/v1/assistant`），前端跑 Vite dev server 连真实后端（`.env.local` `VITE_USE_MOCK=false`）。集成测试用真实 HTTP + SSE，验证权限矩阵、数据归属、流式生命周期、中断、异常路径、持久化、Mock 切换不破。

**Tech Stack:** pytest（后端）、vitest（前端）、Playwright（可选端到端）、MySQL（真实数据库）。

**Spec:** `docs/prd/PROJECT_SPEC_V4.md` §十一验收清单、§五接口契约、§六调用时序、§六.1 上游异常；基线 `docs/prd/PROJECT_SPEC_V3.md` §4.5 认证机制。

## Global Constraints

- 集成测试必须用真实后端 + 真实数据库（非 Mock），前端 `.env.local` 保持 `VITE_USE_MOCK=false`。
- 演示用 DeepSeek Key 由开发者本地填入，不得提交入库；Key 无效时本身就是异常路径验收样例。
- 上游调用超时 60s。
- SSE 用 `fetch` + `ReadableStream`，停止用 `AbortController`。
- 权限编码总数 59（56 + 3 个 `assistant:*`）。
- 会话与消息仅本人可见，跨用户 `code=404`。
- 现有 `/conversations` 旧 Mock 页不改造、不破。

## Review Focus

1. **端到端流式对话**：admin 登录 → 选 DeepSeek → 发消息 → 看到逐字流式 → 停止按钮立即终止且 partial。Task 2 的 e2e 测试必须覆盖。
2. **viewer 完全隔离**：viewer 登录 → 菜单不可见 → 手动 POST 返回 403。Task 1 的权限矩阵测试必须覆盖。
3. **跨用户 404**：用户 A 会话被用户 B 访问 → 404。Task 1 的归属测试必须覆盖。
4. **上游失败优雅降级**：Key 无效 → SSE error 事件 + 消息 failed + HTTP 200。Task 3 的异常测试必须覆盖。
5. **回归不破**：`pytest` 全绿、`/conversations` 旧页行为不变、Mock 模式可玩。Task 4 的回归测试必须覆盖。

---

## File Structure

- Test: `tests/integration/test_assistant_e2e.py` — 后端驱动的端到端验收
- Test: `tests/integration/test_permission_matrix.py` — 三类账号 × 7 端点权限矩阵
- Test: `tests/integration/test_data_isolation.py` — 跨用户归属
- Test: `tests/integration/test_stream_lifecycle.py` — SSE 正常/失败/中断
- Test: `tests/integration/test_regression.py` — 旧功能不破
- Doc: `docs/design/plans/v4-acceptance-report.md` — 验收报告模板

---

### Task 1: 权限矩阵 + 数据归属端到端

**Files:**
- Test: `tests/integration/test_permission_matrix.py`
- Test: `tests/integration/test_data_isolation.py`

**Interfaces:**
- Consumes: 后端 Task 2 权限、Task 4 会话 API；三类账号 fixture（admin/operator/viewer）

- [ ] **Step 1: 写失败测试 — 7 端点 × 3 角色矩阵**

覆盖 Review Focus #2、#3：
```python
@pytest.mark.parametrize("role,endpoint,method,expected_code", [
    ("admin", "/assistant/conversations", "POST", 200),
    ("operator", "/assistant/conversations", "POST", 200),
    ("viewer", "/assistant/conversations", "POST", 403),
    ("viewer", "/assistant/conversations", "GET", 200),  # 只读
    ("viewer", "/assistant/models", "GET", 403),  # chat 编码
    ...
])
def test_permission_matrix(role, endpoint, method, expected_code):
    ...

def test_cross_user_conversation_404(user_a_client, user_b_conversation):
    r = user_a_client.get(f"/api/v1/assistant/conversations/{user_b_conversation}")
    assert r.json()["code"] == 404
```

- [ ] **Step 2: 跑测试确认失败**

Run: `pytest tests/integration/test_permission_matrix.py tests/integration/test_data_isolation.py -v`
Expected: FAIL（前后端未全通）

- [ ] **Step 3: 跑通后端 + 前端联调环境**

确保后端 `init_data` 已注册 59 编码、3 角色授予；前端 `permissionStore` 正确拉取并过滤菜单。

- [ ] **Step 4: 跑测试确认通过**

Run: `pytest tests/integration/test_permission_matrix.py tests/integration/test_data_isolation.py -v`
Expected: PASS

- [ ] **Step 5: 提交**

```bash
git add tests/integration/test_permission_matrix.py tests/integration/test_data_isolation.py
git commit -m "test(assistant): e2e permission matrix + data isolation"
```

---

### Task 2: 端到端流式对话（正常路径）

**Files:**
- Test: `tests/integration/test_assistant_e2e.py`

**Interfaces:**
- Consumes: 后端 Task 6 流式端点；前端可选用 Playwright 或直接打 API

- [ ] **Step 1: 写失败测试 — 正常流式 + 停止 partial**

覆盖 Review Focus #1：
```python
def test_full_stream_flow(admin_client, demo_conversation):
    # 发消息
    r = admin_client.post(f"/api/v1/assistant/conversations/{demo_conversation}/messages",
                          json={"content":"你好"}, stream=True)
    events = parse_sse(r)
    assert any(e["type"]=="delta" for e in events)
    assert events[-1]["type"]=="done"
    # 刷新后历史在
    r2 = admin_client.get(f"/api/v1/assistant/conversations/{demo_conversation}")
    assert any(m["role"]=="user" and m["content"]=="你好" for m in r2.json()["data"]["messages"])

def test_stop_leaves_partial(admin_client, demo_conversation):
    # 用 httpx async + 中断
    ...
    assert msg.status == "partial" and msg.content
```

- [ ] **Step 2: 跑测试确认失败**

Run: `pytest tests/integration/test_assistant_e2e.py -v`
Expected: FAIL

- [ ] **Step 3: 联调**

后端 `stream_message` + 前端 `useStreamChat` 对齐 SSE 事件格式与中断语义。

- [ ] **Step 4: 跑测试确认通过**

Run: `pytest tests/integration/test_assistant_e2e.py -v`
Expected: PASS

- [ ] **Step 5: 提交**

```bash
git add tests/integration/test_assistant_e2e.py
git commit -m "test(assistant): e2e streaming flow + abort partial"
```

---

### Task 3: 上游异常路径

**Files:**
- Test: `tests/integration/test_stream_lifecycle.py`

**Interfaces:**
- Consumes: 后端 Task 6 异常处理；无效 Key fixture

- [ ] **Step 1: 写失败测试 — Key 无效 / 超时 / 模型不可用**

覆盖 Review Focus #4：
```python
def test_invalid_key(admin_client, conv_with_bad_key):
    r = admin_client.post(f"/api/v1/assistant/conversations/{conv_with_bad_key}/messages",
                          json={"content":"hi"}, stream=True)
    events = parse_sse(r)
    assert events[-1]["type"]=="error"
    assert msg_repo.get_last_assistant(conv_with_bad_key).status == "failed"
    assert r.status_code == 200  # HTTP 仍 200

def test_model_unavailable_on_create(admin_client):
    r = admin_client.post("/api/v1/assistant/conversations", json={"model_id": unavailable_model})
    assert r.json()["code"] == 400
```

- [ ] **Step 2: 跑测试确认失败**

Run: `pytest tests/integration/test_stream_lifecycle.py -v`
Expected: FAIL

- [ ] **Step 3: 联调异常路径**

后端 `except` 上游异常 → error 事件 + failed；前端 `useStreamChat` 收到 error → 气泡转红 + 错误文案。

- [ ] **Step 4: 跑测试确认通过**

Run: `pytest tests/integration/test_stream_lifecycle.py -v`
Expected: PASS

- [ ] **Step 5: 提交**

```bash
git add tests/integration/test_stream_lifecycle.py
git commit -m "test(assistant): upstream failure / timeout / unavailable model paths"
```

---

### Task 4: 回归不破 + Mock 模式

**Files:**
- Test: `tests/integration/test_regression.py`

**Interfaces:**
- Consumes: 全部前序任务 + 既有测试套件

- [ ] **Step 1: 写回归测试**

覆盖 Review Focus #5：
```python
def test_pytest_all_green():
    # 聚合跑全量
    ...

def test_old_conversations_page_unchanged():
    # /conversations 旧 Mock 页行为不变
    ...

def test_mock_mode_self_consistent():
    # VITE_USE_MOCK=true 时 /assistant 假流式可玩
    ...
```

- [ ] **Step 2: 跑全量**

Run: `pytest -v && cd app && npm run test && npm run build`
Expected: PASS

- [ ] **Step 3: 提交**

```bash
git add tests/integration/test_regression.py
git commit -m "test(assistant): regression + mock mode self-consistency"
```

---

### Task 5: 验收报告

**Files:**
- Create: `docs/design/plans/v4-acceptance-report.md`

**Interfaces:**
- Consumes: 全部前序任务

- [ ] **Step 1: 按验收清单逐项核对并填写报告**

按 V4 §十一 8 条验收项逐项记录通过/失败、证据（截图/日志）、遗留。

- [ ] **Step 2: 提交**

```bash
git add docs/design/plans/v4-acceptance-report.md
git commit -m "docs(assistant): V4 acceptance report"
```
