# V4 智能助手 — 前端模块实现计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 在现有 Vue3 + Vite 前端新增 `/assistant` 页面，对接后端 SSE 流式对话 API，实现会话列表、模型选择、流式渲染、停止中断、Mock 模式切换。

**Architecture:** 遵循现有 `app/src/services/` + `app/src/pages/` 分层。新增 `services/assistant.ts`（Mock/API 切换，沿用 §6.4 模式）+ `pages/assistant/` 组件。SSE 用 `fetch()` + `ReadableStream`（非 `EventSource`，因需携带 `Authorization` 头），停止用 `AbortController`。UI 视觉与交互对齐 `docs/design/ui/v10_assistant.html` 原型与 `DESIGN.md` / `tokens.css` token 系统。

**Tech Stack:** Vue3 + Vite + Pinia + Vue Router 7、TypeScript、`fetch` + `ReadableStream`、`AbortController`、Mock 切换（`VITE_USE_MOCK`）。

**Spec:** `docs/prd/PROJECT_SPEC_V4.md` §七前端交互、§5.2 消息流式；视觉基线 `docs/design/ui/v10_assistant.html` + `docs/design/ui/DESIGN.md` + `docs/design/ui/tokens.css` + `docs/design/ui/BOUNDARIES.md`。

## Global Constraints

- 前端工程目录 `app/src/`，服务层 `app/src/services/`，页面 `app/src/pages/`，路由 `app/src/router/`。
- Mock/API 切换沿用现有 §6.4 模式：`VITE_USE_MOCK=true` 走 `services/mock/assistant.ts`，否则走真实 API。
- `.env.local` 已设 `VITE_USE_MOCK=false`、`VITE_API_BASE` 指向 `/api/v1`。
- SSE 必须用 `fetch()` + `ReadableStream`，带 `Authorization: Bearer <token>`；不可用 `EventSource`。
- 停止按钮用 `AbortController` 中断 fetch。
- 视觉遵循 `tokens.css` token：240px 深墨蓝侧栏、白卡无阴影 12px 圆角、暖金=用户动作 / 冷蓝=系统状态。
- 会话绑定单模型，会话内不可换模型。
- 会话列表显示最近 10 条（V4 §7.3）。
- viewer 无「智能助手」菜单（`permissionStore` 过滤）。
- 不改造现有 `/conversations` Mock 页（V4 §7.4 裁定）。

## Review Focus

1. **停止按钮立即终止输出**：点击「停止」→ 流式 delta 立即停、消息保留为 `partial`（对应后端 partial 状态）。Task 4 的中断测试必须覆盖。
2. **上游 error 事件页面有提示**：SSE 收到 `error` 事件 → 气泡转红底 + 错误文案，HTTP 仍 200。Task 4 的异常路径测试必须覆盖。
3. **viewer 菜单不可见且直接访问路由被拦**：`permissionStore` 不含 `assistant:chat` → 侧栏无入口；手动访问 `/assistant` → 路由守卫拦或页面空态。Task 2 的权限测试必须覆盖。
4. **刷新后历史会话与消息仍在**：刷新 `/assistant` → 从后端重新拉列表 + 当前会话消息，不丢。Task 5 的持久化测试必须覆盖。
5. **Mock 模式与真实模式交互形态一致**：`VITE_USE_MOCK=true` 时逐字吐演示文案，停止/error 行为自洽。Task 3 的 Mock 测试必须覆盖。

---

## File Structure

- Create: `app/src/services/assistant.ts` — API 封装 + Mock/API 切换导出
- Create: `app/src/services/mock/assistant.ts` — Mock 演示数据 + 假流式
- Create: `app/src/pages/assistant/AssistantPage.vue` — 主页面（双栏布局）
- Create: `app/src/pages/assistant/components/ConversationList.vue` — 左栏会话列表 + 新建弹窗
- Create: `app/src/pages/assistant/components/ChatWindow.vue` — 右栏聊天窗 + 流式渲染 + 停止
- Create: `app/src/pages/assistant/components/ModelSelector.vue` — 模型下拉（仅 available）
- Create: `app/src/pages/assistant/composables/useStreamChat.ts` — SSE fetch + AbortController 封装
- Modify: `app/src/router/index.ts` — 新增 `/assistant` 路由
- Modify: `app/src/layouts/` 或侧边栏组件 — 插入「智能助手」菜单项（工具管理之后、对话日志之前）
- Modify: `app/src/stores/permission.ts`（如需） — 确认 viewer 过滤逻辑
- Test: `app/src/pages/assistant/__tests__/AssistantPage.spec.ts`
- Test: `app/src/pages/assistant/__tests__/useStreamChat.spec.ts`

---

### Task 1: 路由 + 侧边栏菜单 + 权限守卫

**Files:**
- Modify: `app/src/router/index.ts`
- Modify: 侧边栏组件（`app/src/layouts/` 下）
- Test: `app/src/pages/assistant/__tests__/route.spec.ts`

**Interfaces:**
- Consumes: `permissionStore`（现有）
- Produces: `/assistant` → `AssistantPage` 路由；侧栏菜单「智能助手 ✨」置于工具管理之后、对话日志之前，权限 `assistant:chat`

- [ ] **Step 1: 写失败测试 — 路由存在 + viewer 不可见菜单**

```typescript
it("registers /assistant route", () => {
  expect(router.resolve("/assistant").name).toBe("assistant");
});
it("hides assistant menu for viewer", () => {
  setPermissions(["assistant:conversation:read"]); // viewer
  const items = renderSidebar();
  expect(items.find(i => i.to === "/assistant")).toBeUndefined();
});
it("shows assistant menu after tools", () => {
  setPermissions(["assistant:chat"]);
  const items = renderSidebar();
  const toolsIdx = items.findIndex(i => i.to === "/tools");
  const assistantIdx = items.findIndex(i => i.to === "/assistant");
  expect(assistantIdx).toBeGreaterThan(toolsIdx);
});
```

- [ ] **Step 2: 跑测试确认失败**

Run: `vitest run app/src/pages/assistant/__tests__/route.spec.ts`
Expected: FAIL（路由未注册）

- [ ] **Step 3: 注册路由 + 菜单项**

`router/index.ts` 增 `path: "/assistant"` 懒加载 `AssistantPage`。侧栏组件按工具管理之后、对话日志之前插入菜单项，`v-if` 绑 `permissionStore.has("assistant:chat")`。

- [ ] **Step 4: 跑测试确认通过**

Run: `vitest run app/src/pages/assistant/__tests__/route.spec.ts`
Expected: PASS

- [ ] **Step 5: 提交**

```bash
git add app/src/router/index.ts app/src/layouts/ app/src/pages/assistant/__tests__/route.spec.ts
git commit -m "feat(assistant): /assistant route + sidebar menu with permission guard"
```

---

### Task 2: services/assistant.ts + Mock 切换

**Files:**
- Create: `app/src/services/assistant.ts`
- Create: `app/src/services/mock/assistant.ts`
- Test: `app/src/services/__tests__/assistant.spec.ts`

**Interfaces:**
- Consumes: 现有 `request` 封装（axios/fetch）+ `VITE_USE_MOCK` + token
- Produces:
  - `listConversations(page, pageSize): Promise<PageResult<Conversation>>`
  - `getConversation(id): Promise<ConversationDetail>`
  - `createConversation(modelId, title?, systemPrompt?): Promise<Conversation>`
  - `updateConversation(id, title): Promise<Conversation>`
  - `deleteConversation(id): Promise<void>`
  - `listModels(): Promise<Model[]>`
  - `streamMessage(convId, content, signal: AbortSignal): AsyncIterable<SSEEvent>` — SSE 事件迭代器
  - `SSEEvent = { type: "delta"|"done"|"error", content?, message_id?, usage?, message? }`

- [ ] **Step 1: 写失败测试 — API 封装与 Mock 切换**

```typescript
it("listConversations calls /api/v1/assistant/conversations", async () => {
  mockApi.get("/api/v1/assistant/conversations").reply(200, { items: [...], total: 1 });
  const r = await listConversations(1, 10);
  expect(r.items.length).toBe(1);
});
it("mock mode returns demo conversations", async () => {
  setEnv("VITE_USE_MOCK", "true");
  const r = await listConversations(1, 10);
  expect(r.items.some(c => c.title.includes("演示"))).toBe(true);
});
it("streamMessage yields delta then done", async () => {
  const events = [];
  for await (const e of streamMessage(1, "hi", new AbortController().signal)) events.push(e);
  expect(events[0].type).toBe("delta");
  expect(events.at(-1).type).toBe("done");
});
```

- [ ] **Step 2: 跑测试确认失败**

Run: `vitest run app/src/services/__tests__/assistant.spec.ts`
Expected: FAIL

- [ ] **Step 3: 实现 `assistant.ts` + `mock/assistant.ts`**

`assistant.ts`：按 `import.meta.env.VITE_USE_MOCK` 切换真实 API 与 mock。真实 API 用现有 `request` 封装；`streamMessage` 用 `fetch(url, { headers: { Authorization: `Bearer ${token}` }, signal })` + `response.body.getReader()` 解析 `data: {...}\n\n` 为 `SSEEvent` async iterable。`mock/assistant.ts`：5 条演示会话（覆盖 completed/partial/failed），`streamMessage` 用 `setInterval` 逐字吐演示文案，支持 `signal` 中断后 yield `done`（partial）。

- [ ] **Step 4: 跑测试确认通过**

Run: `vitest run app/src/services/__tests__/assistant.spec.ts`
Expected: PASS

- [ ] **Step 5: 提交**

```bash
git add app/src/services/assistant.ts app/src/services/mock/assistant.ts app/src/services/__tests__/assistant.spec.ts
git commit -m "feat(assistant): service layer with API/Mock switch + SSE stream parser"
```

---

### Task 3: useStreamChat composable（SSE + AbortController）

**Files:**
- Create: `app/src/pages/assistant/composables/useStreamChat.ts`
- Test: `app/src/pages/assistant/__tests__/useStreamChat.spec.ts`

**Interfaces:**
- Consumes: `streamMessage` from Task 2
- Produces: `useStreamChat()` 返回 `{ status, currentMessage, error, send(convId, content), stop() }`；`status: "idle"|"streaming"|"done"|"partial"|"failed"`

- [ ] **Step 1: 写失败测试 — 流式状态机**

覆盖 Review Focus #1（停止 partial）、#2（error 提示）、#5（Mock 一致）：
```typescript
it("stop() during streaming leaves partial", async () => {
  const { send, stop, status } = useStreamChat();
  const p = send(1, "hi");
  stop();
  await p;
  expect(status.value).toBe("partial");
});
it("error event sets failed", async () => {
  mockStreamError();
  const { send, status, error } = useStreamChat();
  await send(1, "hi");
  expect(status.value).toBe("failed");
  expect(error.value).toBeTruthy();
});
```

- [ ] **Step 2: 跑测试确认失败**

Run: `vitest run app/src/pages/assistant/__tests__/useStreamChat.spec.ts`
Expected: FAIL

- [ ] **Step 3: 实现 `useStreamChat.ts`**

内部持 `AbortController`。`send`：调 `streamMessage`，逐 event 更新 `currentMessage`（delta 追加内容）、`status`（done→completed / error→failed）；`stop`：调 `AbortController.abort()`，`status` 置 `partial`，保留 `currentMessage`。

- [ ] **Step 4: 跑测试确认通过**

Run: `vitest run app/src/pages/assistant/__tests__/useStreamChat.spec.ts`
Expected: PASS

- [ ] **Step 5: 提交**

```bash
git add app/src/pages/assistant/composables/useStreamChat.ts app/src/pages/assistant/__tests__/useStreamChat.spec.ts
git commit -m "feat(assistant): useStreamChat composable with abort/partial/failed state"
```

---

### Task 4: ConversationList + ChatWindow + ModelSelector 组件

**Files:**
- Create: `app/src/pages/assistant/components/ConversationList.vue`
- Create: `app/src/pages/assistant/components/ChatWindow.vue`
- Create: `app/src/pages/assistant/components/ModelSelector.vue`
- Test: `app/src/pages/assistant/__tests__/AssistantPage.spec.ts`

**Interfaces:**
- Consumes: Task 2 service + Task 3 composable；视觉对齐 `v10_assistant.html`
- Produces: 双栏布局页面，会话列表（最近 10 条）+ 模型选择器 + 流式聊天窗 + 停止按钮 + 删除弹窗

- [ ] **Step 1: 写失败测试 — 组件交互**

```typescript
it("renders conversation list from service", async () => {
  mount(AssistantPage);
  await flushPromises();
  expect(screen.findAllByTestId("conv-item")).toHaveLength(/* demo count */);
});
it("shows stop button during streaming", async () => {
  const { send } = useStreamChat();
  send(1, "hi");
  expect(screen.getByRole("button", { name: /停止/ })).toBeEnabled();
});
it("delete conversation removes from list", async () => {
  // ...
});
```

- [ ] **Step 2: 跑测试确认失败**

Run: `vitest run app/src/pages/assistant/__tests__/AssistantPage.spec.ts`
Expected: FAIL

- [ ] **Step 3: 实现三个组件**

视觉严格对齐 `v10_assistant.html` 与 `tokens.css`：240px 侧栏、300px 左栏会话卡 + 右弹性聊天窗、白卡 12px 圆角无阴影、暖金主操作 / 冷蓝系统状态、消息气泡（用户暖金+尾角 / AI 灰底+尾角）、状态徽章四态（completed 青 / streaming 蓝 / partial 琥珀 / failed 红）、停止按钮描边红、新建会话弹窗（模型 select + 标题 + 系统提示词）、删除确认弹窗（带不可恢复说明）。`ConversationList` 取 `listConversations` 最近 10 条。`ChatWindow` 用 `useStreamChat`。`ModelSelector` 取 `listModels` 仅 available。

- [ ] **Step 4: 跑测试确认通过**

Run: `vitest run app/src/pages/assistant/__tests__/AssistantPage.spec.ts`
Expected: PASS

- [ ] **Step 5: 提交**

```bash
git add app/src/pages/assistant/components/ app/src/pages/assistant/__tests__/AssistantPage.spec.ts
git commit -m "feat(assistant): ConversationList + ChatWindow + ModelSelector components"
```

---

### Task 5: AssistantPage 组装 + 持久化刷新

**Files:**
- Create: `app/src/pages/assistant/AssistantPage.vue`
- Test: `app/src/pages/assistant/__tests__/AssistantPage.spec.ts`（增刷新用例）

**Interfaces:**
- Consumes: Task 1–4

- [ ] **Step 1: 写失败测试 — 刷新后历史在**

覆盖 Review Focus #4：
```typescript
it("persists history across reload", async () => {
  mount(AssistantPage);
  await send("hello");
  // 模拟刷新：重挂载
  unmount();
  mount(AssistantPage);
  await flushPromises();
  expect(screen.findByText("hello")).toBeInTheDocument();
});
```

- [ ] **Step 2: 跑测试确认失败**

Run: `vitest run app/src/pages/assistant/__tests__/AssistantPage.spec.ts`
Expected: FAIL

- [ ] **Step 3: 实现 `AssistantPage.vue`**

组装三组件 + 会话切换状态（当前 `conversationId` pinia 或本地 ref）。挂载时拉列表 + 当前会话消息。切换会话时拉该会话近 20 条消息。

- [ ] **Step 4: 跑测试确认通过**

Run: `vitest run app/src/pages/assistant/__tests__/AssistantPage.spec.ts`
Expected: PASS

- [ ] **Step 5: 提交**

```bash
git add app/src/pages/assistant/AssistantPage.vue app/src/pages/assistant/__tests__/AssistantPage.spec.ts
git commit -m "feat(assistant): AssistantPage assembly + history persistence on reload"
```

---

### Task 6: 全局视觉回归 + 验收

**Files:**
- Test: `app/src/pages/assistant/__tests__/visual.spec.ts`

**Interfaces:**
- Consumes: 全部前序任务

- [ ] **Step 1: 写视觉/交互回归测试**

覆盖 token 对齐、v1–v9 侧栏同步、index.html v10 卡片、56→59 权限 chip。

- [ ] **Step 2: 跑全量前端测试**

Run: `npm run test && npm run build`
Expected: PASS

- [ ] **Step 3: 提交**

```bash
git add app/src/pages/assistant/__tests__/visual.spec.ts
git commit -m "test(assistant): visual + acceptance regression"
```
