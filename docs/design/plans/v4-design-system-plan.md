# V4 智能助手 — 设计系统与工程基线计划

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 将 `docs/design/ui/` 与 `docs/design/db/` 的设计产物固化为前后端可执行的工程基线——token 系统、组件复用约定、DB schema 落地、Mock 数据对齐——为后端 / 前端 / 集成三个计划书提供唯一事实来源。

**Architecture:** 设计系统侧：`tokens.css` 作为前端唯一 token 来源，`DESIGN.md` / `BOUNDARIES.md` / `SCREENS.md` 记录组件边界与逐屏规格。数据库侧：`script.sql` / `init_data.sql` 作为 MySQL 建库建表与初始化数据来源，`ER.html` / `physical_schema.html` 为概念/物理模型。本计划书负责把这些设计产物与代码工程对接（token 引入前端构建、DB 脚本进入迁移与 init_data、Mock 数据对齐）。

**Tech Stack:** CSS custom properties（token）、MySQL 5.7/8.0、Alembic、Vite、Vue3。

**Spec:** `docs/prd/PROJECT_SPEC_V4.md`（全篇）；设计基线 `docs/design/ui/DESIGN.md`、`docs/design/ui/tokens.css`、`docs/design/ui/BOUNDARIES.md`、`docs/design/ui/SCREENS.md`、`docs/design/ui/v10_assistant.html`；数据库基线 `docs/design/db/script.sql`、`docs/design/db/init_data.sql`、`docs/design/db/ER.html`、`docs/design/db/physical_schema.html`；命名裁定 `docs/adr/0001-assistant-model-chat-not-agent-runtime.md`。

## Global Constraints

- 前端 token 唯一来源是 `docs/design/ui/tokens.css`，禁止在组件里硬编码颜色/圆角/间距。
- 组件边界遵循 `docs/design/ui/BOUNDARIES.md`（如 `.modal-box` 12px 归 `--rc-radius-lg`、`.login-card` 14px 归 `--rc-radius-xl`）。
- DB schema 以 `docs/design/db/script.sql` 为准，17 张表（V3 基线 15 + V4 conversations/messages），MySQL 5.7/8.0 兼容（用 `KEY` 不是 `INDEX`）。
- 初始化数据以 `docs/design/db/init_data.sql` 为准，权限编码 56 → 59（3 个 `assistant:*`）。
- 命名裁定（ADR-0001）：「智能助手」= 裸模型对话，与 Agent 运行时解耦，后者推迟且另立名称。
- v10 原型 `docs/design/ui/v10_assistant.html` 是前端实现视觉与交互的唯一参照。

## Review Focus

1. **token 唯一性**：组件里不出现硬编码颜色/圆角，全走 `--rc-*` 变量。Task 1 的 token 扫描测试必须覆盖。
2. **DB 脚本可重放**：`script.sql` + `init_data.sql` 在干净 MySQL 上一次跑通，幂等。Task 2 的脚本验证必须覆盖。
3. **Mock 数据与 init_data 对齐**：前端 `services/mock/assistant.ts` 的演示会话与 `init_data.sql` 的演示数据在结构上一致（同一模型、同三类状态样例）。Task 3 的对齐测试必须覆盖。
4. **组件边界不漂移**：`v10_assistant.html` 实现后的页面与 `SCREENS.md` 逐区块规格一致。Task 4 的视觉回归必须覆盖。
5. **命名裁定不被违反**：代码与文档中「智能助手」不与 Agent 运行时混用，`assistant:*` 编码不覆盖 Agent 侧。Task 5 的命名审计必须覆盖。

---

## File Structure

- Modify: `app/src/styles/tokens.css`（从 `docs/design/ui/tokens.css` 引入或同步）
- Modify: `app/src/styles/global.css`（确认 `--rc-radius-*` 等变量被引用，无硬编码）
- Verify: `docs/design/db/script.sql` / `init_data.sql`（作为 Alembic + init_data 的事实来源）
- Create: `scripts/db/init.sh`（可选，一键建库建表 + 初始化）
- Create: `docs/design/plans/v4-design-baseline-report.md` — 基线核对报告

---

### Task 1: token 系统落地到前端构建

**Files:**
- Modify: `app/src/styles/tokens.css`
- Modify: `app/src/styles/global.css`
- Test: `app/src/styles/__tests__/tokens.test.ts`（或 lint 规则）

**Interfaces:**
- Consumes: `docs/design/ui/tokens.css`、`docs/design/ui/BOUNDARIES.md`
- Produces: 前端构建中可用的 `--rc-*` token 全集，组件禁止硬编码颜色/圆角/间距

- [ ] **Step 1: 写失败测试 — token 扫描**

覆盖 Review Focus #1：
```typescript
it("no hardcoded colors in components", () => {
  const files = glob("app/src/pages/**/*.vue");
  for (const f of files) {
    const content = read(f);
    expect(content).not.toMatch(/#[0-9a-fA-F]{3,8}\b/); // 禁止硬编码颜色
  }
});
it("tokens.css defines --rc-radius-lg/--rc-radius-xl", () => {
  const css = read("app/src/styles/tokens.css");
  expect(css).toContain("--rc-radius-lg");
  expect(css).toContain("--rc-radius-xl");
});
```

- [ ] **Step 2: 跑测试确认失败**

Run: `vitest run app/src/styles/__tests__/tokens.test.ts`
Expected: FAIL（若仍有硬编码）

- [ ] **Step 3: 同步 token + 清理硬编码**

把 `docs/design/ui/tokens.css` 同步到 `app/src/styles/tokens.css`；`global.css` 中 `.modal-box` / `.login-card` 等引用 `--rc-radius-*` 变量（与 `BOUNDARIES.md` 裁定一致）；扫描 `app/src/pages/**/*.vue` 清除硬编码颜色/圆角。

- [ ] **Step 4: 跑测试确认通过**

Run: `vitest run app/src/styles/__tests__/tokens.test.ts`
Expected: PASS

- [ ] **Step 5: 提交**

```bash
git add app/src/styles/tokens.css app/src/styles/global.css app/src/styles/__tests__/tokens.test.ts
git commit -m "feat(design): land token system + remove hardcoded values"
```

---

### Task 2: DB 脚本可重放验证

**Files:**
- Verify: `docs/design/db/script.sql`、`docs/design/db/init_data.sql`
- Create: `scripts/db/init.sh`（可选）
- Test: `tests/db/test_scripts_replayable.py`

**Interfaces:**
- Consumes: `docs/design/db/script.sql` / `init_data.sql`、干净 MySQL 实例
- Produces: 一次跑通的建库 + 17 表 + 初始化数据（59 权限）

- [ ] **Step 1: 写失败测试 — 脚本幂等可重放**

覆盖 Review Focus #2：
```python
def test_scripts_run_clean_on_fresh_db():
    drop_and_create_db("test_chenguang")
    run_sql("docs/design/db/script.sql")
    run_sql("docs/design/db/init_data.sql")
    assert count_tables() == 17
    assert count_permissions() == 59

def test_scripts_idempotent():
    # 再跑一次 init_data 不报错、不重复
    run_sql("docs/design/db/init_data.sql")
    assert count_permissions() == 59  # 不翻倍
```

- [ ] **Step 2: 跑测试确认失败**

Run: `pytest tests/db/test_scripts_replayable.py -v`
Expected: FAIL（若脚本未对齐或不可重放）

- [ ] **Step 3: 修脚本到可重放**

确认 `script.sql` 用 `CREATE TABLE IF NOT EXISTS`、`init_data.sql` 用 `INSERT ... ON DUPLICATE KEY UPDATE` 或 `INSERT IGNORE`；17 表字段与 V4 §4.1 + V3 §4.6 一致；权限 59 条。

- [ ] **Step 4: 跑测试确认通过**

Run: `pytest tests/db/test_scripts_replayable.py -v`
Expected: PASS

- [ ] **Step 5: 提交**

```bash
git add docs/design/db/script.sql docs/design/db/init_data.sql tests/db/test_scripts_replayable.py scripts/db/init.sh
git commit -m "fix(db): make script.sql/init_data.sql replayable + 17 tables / 59 perms"
```

---

### Task 3: Mock 数据与 init_data 对齐

**Files:**
- Modify: `app/src/services/mock/assistant.ts`
- Test: `app/src/services/__tests__/mock_alignment.spec.ts`

**Interfaces:**
- Consumes: `docs/design/db/init_data.sql` 演示数据、`docs/design/ui/v10_assistant.html` 演示会话
- Produces: 前端 Mock 演示会话与 init_data 演示数据结构一致（DeepSeek 模型、completed/partial/failed 三态）

- [ ] **Step 1: 写失败测试 — Mock 对齐**

覆盖 Review Focus #3：
```typescript
it("mock conversations match init_data structure", async () => {
  setEnv("VITE_USE_MOCK","true");
  const convs = await listConversations(1,10);
  expect(convs.items.some(c => c.model_id === deepseek_model_id)).toBe(true);
  const statuses = new Set(convs.items.flatMap(c => c.messages?.map(m => m.status)));
  expect(statuses.has("completed")).toBe(true);
  expect(statuses.has("partial")).toBe(true);
  expect(statuses.has("failed")).toBe(true);
});
```

- [ ] **Step 2: 跑测试确认失败**

Run: `vitest run app/src/services/__tests__/mock_alignment.spec.ts`
Expected: FAIL

- [ ] **Step 3: 对齐 Mock 数据**

`services/mock/assistant.ts` 的演示会话：模型 id 与 `init_data.sql` 的 `deepseek-chat` 一致；5 条会话覆盖 completed/partial/failed 三态，与 `v10_assistant.html` 演示数据一致。

- [ ] **Step 4: 跑测试确认通过**

Run: `vitest run app/src/services/__tests__/mock_alignment.spec.ts`
Expected: PASS

- [ ] **Step 5: 提交**

```bash
git add app/src/services/mock/assistant.ts app/src/services/__tests__/mock_alignment.spec.ts
git commit -m "feat(assistant): align mock data with init_data + v10 demo"
```

---

### Task 4: v10 页面与 SCREENS.md 视觉回归

**Files:**
- Test: `app/src/pages/assistant/__tests__/visual_baseline.spec.ts`

**Interfaces:**
- Consumes: `docs/design/ui/v10_assistant.html`、`docs/design/ui/SCREENS.md`、`docs/design/ui/DESIGN.md`

- [ ] **Step 1: 写失败测试 — 逐区块视觉对齐**

覆盖 Review Focus #4：
```typescript
it("assistant page matches SCREENS.md v10 spec", async () => {
  mount(AssistantPage);
  // 侧栏 240px、左栏 300px、白卡 12px 圆角、暖金主按钮
  expect(getComputedStyle(sidebar).width).toBe("240px");
  expect(getComputedStyle(convCard).borderRadius).toBe("12px");
  // 状态徽章四态色
  ...
});
```

- [ ] **Step 2: 跑测试确认失败**

Run: `vitest run app/src/pages/assistant/__tests__/visual_baseline.spec.ts`
Expected: FAIL

- [ ] **Step 3: 调整实现到与 SCREENS.md 一致**

逐区块核对：布局尺寸、token 引用、徽章四态色、停止按钮描边红、弹窗结构。

- [ ] **Step 4: 跑测试确认通过**

Run: `vitest run app/src/pages/assistant/__tests__/visual_baseline.spec.ts`
Expected: PASS

- [ ] **Step 5: 提交**

```bash
git add app/src/pages/assistant/__tests__/visual_baseline.spec.ts
git commit -m "test(assistant): visual baseline vs SCREENS.md v10 spec"
```

---

### Task 5: 命名裁定审计

**Files:**
- Test: `tests/audit/test_naming_adr0001.py`

**Interfaces:**
- Consumes: `docs/adr/0001-assistant-model-chat-not-agent-runtime.md`、`docs/GLOSSARY.md`

- [ ] **Step 1: 写失败测试 — 命名审计**

覆盖 Review Focus #5：
```python
def test_no_agent_runtime_misuse_in_assistant_code():
    # assistant 模块代码与文档中不出现 "Agent 运行时" 混用
    assistant_files = glob("src/modules/assistant/**/*.py") + glob("docs/prd/PROJECT_SPEC_V4.md")
    for f in assistant_files:
        content = read(f)
        # assistant:* 编码不覆盖 agent 侧
        assert "assistant:agent" not in content
def test_assistant_codes_not_in_agent_namespace():
    perms = get_all_permissions()
    assistant_codes = {p.code for p in perms if p.code.startswith("assistant:")}
    assert assistant_codes == {"assistant:chat","assistant:conversation:read","assistant:conversation:delete"}
```

- [ ] **Step 2: 跑测试确认失败**

Run: `pytest tests/audit/test_naming_adr0001.py -v`
Expected: FAIL（若有违反）

- [ ] **Step 3: 修正违反处**

清理代码/文档中对「智能助手」与「Agent 运行时」的混用；确认 `assistant:*` 3 个编码不越界。

- [ ] **Step 4: 跑测试确认通过**

Run: `pytest tests/audit/test_naming_adr0001.py -v`
Expected: PASS

- [ ] **Step 5: 提交**

```bash
git add tests/audit/test_naming_adr0001.py
git commit -m "test(audit): enforce ADR-0001 naming boundary"
```

---

### Task 6: 基线核对报告

**Files:**
- Create: `docs/design/plans/v4-design-baseline-report.md`

**Interfaces:**
- Consumes: 全部前序任务

- [ ] **Step 1: 汇总核对结果**

逐项记录：token 落地、DB 脚本可重放、Mock 对齐、视觉回归、命名审计——通过/失败 + 证据 + 遗留。

- [ ] **Step 2: 提交**

```bash
git add docs/design/plans/v4-design-baseline-report.md
git commit -m "docs(design): V4 design baseline report"
```
