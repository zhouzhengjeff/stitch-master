# Repository Guidelines

## Project Structure & Module Organization

本目录是「融创Agent平台」的**规格与原型工作区**，项目内容只有 `docs/`，不含源码、构建系统或测试。

- `docs/prd/PROJECT_SPEC_V3.md`：自包含的全量说明书，是需求的唯一事实来源。它描述的平台代码（`src/`、`app/`、`alembic/`、`test/`）以及 §十三 索引的其他文档（`PROJECT_SPEC_V2.md`、`docs/design/plans/`、`docs/openapi.json` 等）**都不在本目录**，引用前先确认文件存在。
- `docs/ui/`：依据说明书生成的静态 HTML 原型。`index.html` 是入口索引，`v0_login.html`–`v9_system.html` 是各页面（共 10 页）。`v9_system.html` 覆盖系统管理：用户/角色/权限三节、56 权限编码 × 3 角色矩阵，以及 API Key/审计/告警/系统设置四个 Mock 小节（页内锚点 `#roles`、`#perms`、`#api-keys`、`#audit`、`#alerts`、`#settings`）。

版本号容易混淆：说明书版本是 V3；文中「V2 迭代」指**尚未实现**的 RBAC 授权迭代（§五、§6.8）；原型文件名里的 `v0`–`v9` 只是页面序号，与版本无关。状态标记：✅ 已实现、🔲 本期待实现、❌ 未排期。

`.idea/` 和 `.agentbridge/` 是 IDE 与本地工具的状态文件，不属于项目内容。

## Build, Test, and Development Commands

没有构建、lint 或测试工具链。预览原型：

```powershell
start docs\ui\index.html
```

说明书 §九 列出的后端、前端、迁移命令针对平台代码仓库，在此无法执行。

## Coding Style & Naming Conventions

未配置 linter 或 formatter，以现有文件为准。

### 原型（`docs/ui/`）

- 每个页面自包含：样式和脚本全部内联，无外部资源或共享文件。侧边栏和基础样式在 `v1`–`v9` 逐页复制，改导航必须同步所有页面（各页「系统管理」分组现均为指向 `v9_system.html` 的 7 项链接）。
- 文件名为 `v<序号>_<模块>.html`，与 `index.html` 卡片上的 `v<N> · /路由` 对应；新增页面要同时补卡片和各页侧边栏链接。
- 视觉体系：侧边栏 240px、主色 `#2C3E50`、强调色 `#EFA47F`（渐变至 `#E67E22`）、页面底色 `#F5F6FA`。
- 需权限的按钮写作 `class="perm-btn" data-perm="agent:update"`，主操作按钮内嵌 `<span class="perm-tag">🔒 agent:create</span>`。编码必须取自说明书 §5.5 的 56 个权限编码。
- 后端未实现的页面（`v7`、`v8`）在内容区顶部保留 `.mock-banner` 提示。
- 页面文件用单行紧凑 CSS 规则和 2 空格 HTML 缩进，`index.html` 是展开格式；沿用所编辑文件的格式。界面文案为简体中文（`lang="zh-CN"`）。

### 说明书（`docs/prd/`）

- 一级章节用中文数字（一…十四），交叉引用写作 `§5.6`。
- 关键数字在多处重复：76 条路由、56 个权限编码、operator 44 个、viewer 12 个；`docs/ui/index.html` 的标签行也引用了前两个。修改时同步说明书全文和原型。
- 需求裁定记入 §十二；修订说明书时在 §十四「变更记录」表首追加一行（按日期倒序）；功能落地后更新 §1.3 状态表。

## Commit & Pull Request Guidelines

本目录不是 Git 仓库，没有可参考的提交历史。说明书 §8.3 记录的平台约定：提交信息为单行中文摘要（如「知识库文件上传完成」），分支命名 `Feat_xxx`。
