---
name: Rongchuang Agent Platform
colors:
  # ---- Primary Foundation ----
  background: '#F5F6FA'
  on-background: '#2C3E50'
  surface: '#FFFFFF'
  on-surface: '#2C3E50'
  surface-container-lowest: '#FFFFFF'
  surface-container-low: '#FAFBFC'
  surface-container: '#F5F6FA'
  surface-container-high: '#F0F2F5'
  on-surface-variant: '#5D6D7E'
  outline: '#D5DBE3'
  outline-variant: '#E8ECF1'
  outline-subtle: '#F0F2F5'
  surface-tint: '#EFA47F'

  # ---- Brand Shell (dark navigation) ----
  inverse-surface: '#2C3E50'
  on-inverse-surface: '#ECF0F1'
  inverse-surface-variant: '#3A4D62'
  on-inverse-surface-variant: '#AAB8C6'
  inverse-surface-deep: '#34495E'
  inverse-surface-deepest: '#3E5871'
  on-inverse-muted: '#6C8193'
  on-inverse-role: '#7F9AB8'

  # ---- Accent & Interactive ----
  primary: '#EFA47F'
  on-primary: '#FFFFFF'
  primary-deep: '#E67E22'
  on-primary-deep: '#FFFFFF'
  primary-container: '#FDF2E9'
  on-primary-container: '#B05C2A'
  primary-container-high: '#FBE8D8'
  primary-container-highest: '#F0D9C5'
  primary-fixed: '#FEF9E7'
  inverse-primary: '#EFA47F'
  secondary: '#3498DB'
  on-secondary: '#FFFFFF'
  secondary-container: '#EBF5FB'
  on-secondary-container: '#3498DB'
  secondary-container-high: '#D6EAF8'
  link: '#EFA47F'

  # ---- Functional States ----
  success: '#1ABC9C'
  on-success: '#FFFFFF'
  success-container: '#E8F8F5'
  on-success-container: '#1ABC9C'
  warning: '#F39C12'
  on-warning: '#FFFFFF'
  warning-container: '#FEF9E7'
  on-warning-container: '#F39C12'
  warning-note: '#8A6D53'
  warning-note-container: '#FFF9F4'
  warning-note-border: '#F5DCC8'
  error: '#E74C3C'
  on-error: '#FFFFFF'
  error-container: '#FADBD8'
  on-error-container: '#E74C3C'
  error-container-hover: '#FDEDEC'
  info: '#3498DB'
  on-info: '#FFFFFF'
  info-container: '#EBF5FB'
  on-info-container: '#3498DB'
typography:
  display-lg:
    fontFamily: '"PingFang SC", "Microsoft YaHei", sans-serif'
    fontSize: 32px
    fontWeight: '600'
    lineHeight: 1.4
    letterSpacing: '0'
  display-md:
    fontFamily: '"PingFang SC", "Microsoft YaHei", sans-serif'
    fontSize: 26px
    fontWeight: '400'
    lineHeight: 1.3
    letterSpacing: '0'
  headline-md:
    fontFamily: '"PingFang SC", "Microsoft YaHei", sans-serif'
    fontSize: 20px
    fontWeight: '600'
    lineHeight: 1.4
    letterSpacing: '0'
  title-sm:
    fontFamily: '"PingFang SC", "Microsoft YaHei", sans-serif'
    fontSize: 16px
    fontWeight: '600'
    lineHeight: 1.4
    letterSpacing: '0'
  subtitle-sm:
    fontFamily: '"PingFang SC", "Microsoft YaHei", sans-serif'
    fontSize: 15px
    fontWeight: '600'
    lineHeight: 1.4
    letterSpacing: '0'
  body-base:
    fontFamily: '"PingFang SC", "Microsoft YaHei", sans-serif'
    fontSize: 14px
    fontWeight: '400'
    lineHeight: 1.6
    letterSpacing: '0'
  body-md:
    fontFamily: '"PingFang SC", "Microsoft YaHei", sans-serif'
    fontSize: 13.5px
    fontWeight: '400'
    lineHeight: 1.7
    letterSpacing: '0'
  body-strong:
    fontFamily: '"PingFang SC", "Microsoft YaHei", sans-serif'
    fontSize: 13.5px
    fontWeight: '500'
    lineHeight: 1.6
    letterSpacing: '0'
  label-md:
    fontFamily: '"PingFang SC", "Microsoft YaHei", sans-serif'
    fontSize: 13px
    fontWeight: '400'
    lineHeight: 1.5
    letterSpacing: '0'
  table-head:
    fontFamily: '"PingFang SC", "Microsoft YaHei", sans-serif'
    fontSize: 12px
    fontWeight: '600'
    lineHeight: 1.5
    letterSpacing: '0'
  caption:
    fontFamily: '"PingFang SC", "Microsoft YaHei", sans-serif'
    fontSize: 12px
    fontWeight: '400'
    lineHeight: 1.8
    letterSpacing: '0'
  micro-label-caps:
    fontFamily: '"PingFang SC", "Microsoft YaHei", sans-serif'
    fontSize: 11px
    fontWeight: '400'
    lineHeight: 1.5
    letterSpacing: 0.5px
  badge-sm:
    fontFamily: '"PingFang SC", "Microsoft YaHei", sans-serif'
    fontSize: 11.5px
    fontWeight: '500'
    lineHeight: 1.5
    letterSpacing: '0'
  stat-lg:
    fontFamily: '"PingFang SC", "Microsoft YaHei", sans-serif'
    fontSize: 24px
    fontWeight: '600'
    lineHeight: 1.2
    letterSpacing: '0'
  code-sm:
    fontFamily: 'Consolas, Menlo, monospace'
    fontSize: 12.5px
    fontWeight: '400'
    lineHeight: 1.6
    letterSpacing: '0'
rounded:
  xs: 4px
  sm: 6px
  DEFAULT: 8px
  md: 10px
  lg: 12px
  xl: 14px
  full: 9999px
spacing:
  unit: 4px
  xxs: 2px
  xs: 4px
  sm: 8px
  md: 12px
  lg: 16px
  xl: 20px
  2xl: 24px
  3xl: 28px
  4xl: 36px
  gutter: 16px
  margin-mobile: 20px
  margin-desktop: 28px
layout:
  sidebar-width: 240px
  header-height: 60px
  brand-bar-height: 56px
  drawer-widths: 520px / 560px / 600px / 640px
  modal-max-width: 480px
  control-height: 38px
  breakpoints: 1000px / 1100px / 1200px
---

# Design System: 融创Agent平台（Rongchuang Agent Platform）

**来源：** `docs/ui/index.html` + `v0_login.html` … `v9_system.html`（10 页静态原型，样式全部内联）
**基线文档：** `docs/prd/PROJECT_SPEC_V3.md` §13.4
**提取日期：** 2026-12-25 · 由 `stitch::code-to-design` / `stitch::extract-design-md` 从源码反向提取

> 关于本文的两处事实说明，先讲清楚，避免误读：
> 1. **主体视觉取自 `docs/ui/` 静态原型**——它是本工作区唯一完整成形的界面，也是说明书 §13.4 点名的视觉基线（侧边栏 240px、主色 `#2C3E50`、强调 `#EFA47F`）。
> 2. 本 worktree 另有一份 Vue 脚手架 `app-vue/src/styles/global.css`，它定义了一套**近似但不同**的 token（见 §7 Token 分歧）。两者不一致，本文以原型为准，并把分歧如实记录，不做抹平。

## 1. Visual Theme & Atmosphere

这是一个**面向运营人员的控制台**，不是营销站。它的视觉立场非常明确：用一个 240px 的深墨蓝侧栏把「系统」立起来，用大片近白的内容区把「数据」摊开。整体是**冷调、克制、信息密集**的——页面底色 `#F5F6FA` 是带一点蓝的浅灰，卡片是纯白加 1px `#E8ECF1` 的发丝线，几乎没有阴影：层次靠「白卡 + 灰底 + 细线」三层叠出来，而不是靠投影堆。这让界面读起来像一张排好的表格，而不是一叠纸。

唯一的热度来自**暖金 → 焦糖橙的渐变（`#EFA47F → #E67E22`）**。它被严格限定在「要你做决定」的位置上：主操作按钮、当前 Tab、焦点光环、头像、对话气泡里属于你的那一侧、检索结果的命中分数。冷蓝 `#3498DB` 则被留给「系统在说话」的位置——AI 回复、已发布状态、能力标签。一暖一冷，构成这套界面的语义主轴：**暖色 = 你的动作，冷色 = 系统的状态**。密度上，14px 正文、13px 表格、11.5px 徽章、12px 表头一路压下来，卡片内边距 20px 左右，内容区 28px——紧凑但不拥挤，为的是在一屏里塞下 8–9 列的运营数据。

## 2. Color Palette & Roles

### Primary Foundation

| 色名 | Hex | 角色 |
|---|---|---|
| **雾面灰蓝 Mist Gray-Blue** | `#F5F6FA` | 全站画布（body）、已停止徽章底 |
| **纸白 Paper White** | `#FFFFFF` | 卡片、抽屉、弹窗、输入框、次级按钮底 |
| **云灰 Cloud Shell** | `#FAFBFC` | 表头行、行 hover、只读 JSON 块、上传区、Trace 块 |
| **按压灰 Pressed Gray** | `#F0F2F5` | ghost 按钮 hover、AI 气泡底、表格内行分隔线 |
| **发丝线 Hairline** | `#E8ECF1` | 卡片描边、头部分隔、侧栏分组线、表格外框 |
| **输入描边 Input Slate** | `#D5DBE3` | 输入框/搜索框/分页按钮描边、虚线占位框 |
| **深墨蓝 Ink Navy** | `#2C3E50` | 侧栏底色、正文主色（同一色值承担两种角色） |
| **侧栏层 Sidebar Slate** | `#3A4D62` | 侧栏 nav hover/active 底、侧栏分组与用户区分隔线 |
| **登录渐变 Login Depths** | `#2C3E50 → #34495E → #3E5871` | 登录页左侧品牌面板（135°，60% 处过渡） |

### Accent & Interactive

| 色名 | Hex | 角色 |
|---|---|---|
| **暖金 Warm Gold** | `#EFA47F` | 主 CTA 渐变起点、当前 Tab 文字与下划线、焦点描边、卡片 hover 边框、头像/AI 调试气泡（用户侧）、检索命中分数、「查看详情 →」链接 |
| **焦糖橙 Burnt Amber** | `#E67E22` | 主 CTA 渐变终点、次级按钮 hover 文字、角色权限计数 |
| **深赭 Burnt Sienna** | `#B05C2A` | 浅暖底上的强调文字：索引卡编号徽章、验证码字符、回滚警告标题、角色卡脚注 |
| **暖晕 Warm Wash** | `#FDF2E9` / `#FBE8D8` / `#F0D9C5` | 暖色徽章底、验证码斜纹渐变两端与描边 |
| **冷蓝 Steel Blue** | `#3498DB` | AI 头像、已发布/进行中徽章、类型与能力标签、Token 标记、`#D6EAF8` 为其 hover 深化 |

### Typography & Text Hierarchy

| 色名 | Hex | 角色 |
|---|---|---|
| **正文墨蓝 Body Ink** | `#2C3E50` | 正文、标题、表格单元格 |
| **次级石板 Secondary Slate** | `#5D6D7E` | 表头文字、字段 label、代码片段文字、面包屑当前项 |
| **三级灰阶 Tertiary Gray** | `#7F8C8D` | 面包屑、副标题、KPI 标签、图标按钮、Tab 未选中 |
| **弱化灰 Muted Gray** | `#95A5A6` | 次要说明、空态、占位符、时间戳、搜索图标 |
| **侧栏文字 Sidebar Chalk** | `#ECF0F1` | 侧栏整体前景 |
| **侧栏链接 Chalk Line** | `#AAB8C6` | 未激活 nav-item 文字 |
| **侧栏分组标签 Group Label** | `#6C8193` | 大写分组小标签（LOG/系统管理） |
| **侧栏角色注 Role Caption** | `#7F9AB8` | 用户区角色说明行 |

### Functional States

状态色的写法在原型里高度一致：**低饱和底 + 高饱和字 + 12px 圆角胶囊**（徽章统一 `padding:2px 10px; border-radius:12px`）。

| 状态 | 字色 / 底色 | 用于 |
|---|---|---|
| **运行 / 成功** | `#1ABC9C` on `#E8F8F5` | 运行中、启用、正常、已结束、向量化完成、矩阵 ✔ |
| **已发布 / 进行中** | `#3498DB` on `#EBF5FB` | 已发布版本、活跃会话、处理中文档 |
| **草稿 / 待处理** | `#F39C12` on `#FEF9E7` | 草稿版本、待向量化、Mock 标记、回滚提示条 |
| **危险 / 失败** | `#E74C3C` on `#FADBD8`，hover 填充 `#FDEDEC` | 删除按钮、失败文档、必填星号、高优先级告警 |
| **停用 / 中性** | `#7F8C8D` on `#F5F6FA` | 已停止、未配置、已吊销、矩阵 —（占位符用 `#D5DBE3`） |
| **Mock 提示条** | `#8A6D53` on `#FFF9F4`，描边 `#F5DCC8` | `v7`/`v8`/`v9` 顶部「后端未实现」横幅 |

## 3. Typography Rules

### Hierarchy & Weights

字体只有一族：**PingFang SC → Microsoft YaHei → sans-serif**（macOS 与 Windows 各取其原生中文无衬线体）。没有引入任何 Web Font，也不打算引入——这套界面依赖系统字体的即时渲染与零加载成本。它的性格是中性的、工具型的：不追求 geometric 的精致，追求中英混排（`agent:create`、`top_k`、`RAG`）时行高与基线不炸开。

代码位（JSON 编辑器、Trace、权限编码、Key 前缀）单独走 **Consolas / Menlo / monospace**，12.5px，行高 1.6。权限编码 `agent:create` 这类串必须用等宽——它是被逐字符审计的标识符，不是普通文字。

规模阶梯（实测自各页 CSS）：

| 层级 | 字号 / 字重 | 用在哪 |
|---|---|---|
| display-lg | 32px / 600 · lh 1.4 | 登录页左侧主标语（含 `<em>` 暖金断句） |
| display-md | 26px / 400 | 原型索引页 `h1`（与品牌方块同高） |
| headline-md | 20px / 600 | 各页头部标题、KPI 数值、角色卡权限计数 |
| title-sm | 16px / 600 | 抽屉标题、弹窗标题、角色卡名 |
| subtitle-sm | 15px / 600 | 卡片头 `h3`、侧栏品牌名 |
| section-title | 14px / 600 | 抽屉内分组小节（系统提示词 / 模型参数 / RAG 配置） |
| body-base | 14px / 400 · lh 1.6 | body 基准字号 |
| body-md | 13.5px / 400 · lh 1.7 | 表单控件、侧栏 nav、Tab、气泡、文档条目 |
| body-strong | 13.5px / 500 | 按钮文字、用户名、文档名 |
| label-md | 13px / 400 | 字段 label（`#5D6D7E`）、表格正文 13px |
| table-head | 12px / 600 | 表头（`white-space:nowrap`） |
| caption | 12px / 400 · lh 1.8 | 副标题、hint、告警描述、分页统计 |
| badge-sm | 11.5px / 500 | 状态徽章 |
| micro-label-caps | 11px · 大写 · ls 0.5px | 侧栏分组标签（`#6C8193`）、行内次级注 |
| code-sm | 12.5px monospace | JSON 编辑器、Trace、权限编码、Key 前缀 |

### Spacing Principles

标题不加字距（`letter-spacing:0`）——中文标题加字距会破坏字形间距，这套界面只在 11px 大写拉丁标签上用 0.5px。行高呈「越小的文字行高越宽」的反向补偿：数值 1.2，标题 1.4，正文 1.6，表格与气泡 1.7，说明文字 1.8。这是典型的**小字号给呼吸**的读表策略。段落靠 `margin-bottom:16px` 的字段块和 20px 卡片内距分隔，不用首行缩进。文字溢出统一用 `white-space:nowrap` + `text-overflow:ellipsis`（侧栏用户名）或 `nowrap` 强制保留（表头）。

## 4. Component Stylings

### Buttons

按钮体系只有四种变体，共用 `height:38px · border-radius:8px · padding:0 20px · font-size:13.5px · font-weight:500`，形状传达的是「专业控制台」而非玩具——8px 圆角，不方不圆。

- **主按钮 `.btn-primary`**：`linear-gradient(135deg,#EFA47F,#E67E22)` 填充 + 白字，无边框。这是全站唯一使用渐变的地方（另一处是头像与品牌方块）。主按钮内嵌权限徽章 `<span class="perm-tag">🔒 agent:create</span>`（半透明白底 `rgba(255,255,255,.2)`）。
- **次按钮 `.btn-secondary`**：白底 + `#D5DBE3` 描边 + 墨蓝字；hover 时描边转暖金、文字转焦糖橙——**描边变色而不填充**，保持界面的安静。
- **幽灵按钮 `.btn-ghost`**：透明底、`#5D6D7E` 字；hover 填 `#F0F2F5`。
- **危险按钮 `.btn-danger`**：白底 + `#FADBD8` 描边 + `#E74C3C` 字；hover 填 `#FDEDEC`。**危险操作是描边红而非实心红**，避免表格右侧一列刺眼的红块。
- **图标按钮 `.ops button`**：30×30 无边框、`border-radius:6px`、`#7F8C8D`；hover 填 `#F0F2F5` 并转深墨蓝。禁用态 `opacity:.4` + `cursor:not-allowed`。
- 登录页主按钮 42px 高、15px 字号——全站唯一放大的按钮，用于把「登录」这一步单独拎出来。

### Cards, Tables & Drawers

- **卡片**：白底、`#E8ECF1` 描边、`border-radius:12px`，**默认无阴影**；卡片头 `16px/20px` 内距 + 下分隔线，右侧挂 `#EFA47F` 的 12px「全部 →」链接。阴影只在三处出现：抽屉 `-4px 0 24px rgba(44,62,80,.12)`、登录卡 `0 8px 30px rgba(44,62,80,.1)`、弹窗 `0 24px 60px rgba(20,30,40,.3)`——即「浮起来的东西才有影，平铺的东西只有线」；索引卡 hover 用 `0 6px 18px rgba(239,164,127,.18)`，toast 采用 `0 8px 24px rgba(20,30,40,.25)`。
- **表格**：13px；表头 `#FAFBFC` 底、`#5D6D7E` 字、12px/600、不换行；单元格 `12–14px / 16px` 内距、`#F0F2F5` 行线；行 hover 填 `#FAFBFC`（120ms）。序号列固定 48px，操作列固定 110–160px。
- **抽屉**：右滑出，宽 520（Agent）/560（模型·供应商）/600（知识库）/640（对话），`transition:right .3s ease`，56px 头部 + 关闭按钮（36×36，`#95A5A6`）。遮罩 `rgba(44,62,80,.45)`。抽屉内 Tab 与页级 Tab 同一套样式。
- **弹窗 `.modal`**：遮罩 `rgba(44,62,80,.5)`，盒体 `max-width:480px · radius:12px · padding:24px`，进入时 `translateY(-20px)→0`，0.2s。删除确认弹窗必带一句后果说明（「删除后将同时移除其所有版本历史」），危险按钮在右。
- **权限徽章 `.perm-tag`**：`10.5px`（原型内联为 10px）Consolas 等宽、`#B05C2A` 字、`#FDF2E9` 底、`#F5DCC8` 描边、`radius:4px`。需权限的按钮写作 `class="perm-btn" data-perm="agent:update"`——**无权限时隐藏，不是禁用**（§6.8；Vue 侧由 `v-perm` 指令 `removeChild` 实现）。

### Navigation

固定 240px 左侧栏，永不折叠。三段式：**品牌区 56px → 可滚动导航 → 用户区**。

- 品牌区：34×34 暖金渐变圆角方块（内含单字「融」）+ 15px/600 平台名，底部 `#3A4D62` 分隔线。
- nav-item：`10px/14px` 内距、`radius:8px`、`#AAB8C6` 文字、16px 图标列宽 20px；hover 与 active 共用同一状态——`#3A4D62` 底 + 白字，0.15s。**没有左侧指示条**，激活只靠底色与文字提亮。
- 分组：`margin-top:18px · padding-top:14px · border-top:#3A4D62`，标签 11px 大写 `#6C8193` `letter-spacing:.5px`。导航分三组：主模块、日志与统计、系统管理（7 项）。
- 用户区：36px 圆形渐变头像 + 13px 名字 + 11px `#7F9AB8` 角色注。
- 顶部 header 60px 白底、`0 28px` 内距、下发丝线：左 20px/600 页面标题，右 12px 面包屑（`#7F8C8D`，当前项 `#5D6D7E`）。
- 登录页是**分屏**：左侧 1.2 份品牌面板（深墨蓝渐变 + 4 张特性卡），右侧 1 份灰底承载 380px 登录卡。这是全站唯一的非侧栏布局。

### Inputs & Forms

- 字段块：label 13px `#5D6D7E` 置于输入框上方（label 永远可见，不浮起、不 placeholder-only），间距 6px，字段间距 16px。必填用 `#E74C3C` 星号。
- 控件：高 38px、`radius:8px`、`#D5DBE3` 描边、13.5px 白底；textarea 高 100px 可垂直缩放。
- **焦点态是这套界面最鲜明的时刻**：描边转暖金 + `box-shadow:0 0 0 3px rgba(239,164,127,.15)` 的暖金光晕。搜索框 38px 高、左内距 40px 给放大镜图标。
- 两列字段用 `.field-row`（12px gap）；系统设置用 `.grid2`。
- 只读态复用同一套控件加 `readonly`（Agent 详情页），不另设「描述列表」组件。
- JSON 编辑器 `.json-editor`：`#FAFBFC` 底、monospace 12.5px、`radius:8px`、min-height 120–160px——结构化配置一律用等宽块，不当普通 textarea。
- 上传区 `.upload-area`：`2px dashed #D5DBE3`、`radius:10px`、`40px/20px` 内距；hover 与拖拽态**同时**换暖金描边与 `#FEF9E7` 底——整个界面唯一整块变色的交互。

### Domain-Specific Components

这套界面的身份来自这几个专属组件：

- **KPI 卡（工作台/统计）**：白卡 + 48×48 圆角 10 的着色图标盒（四色循环：蓝 `#EBF5FB/#3498DB`、青 `#E8F8F5/#1ABC9C`、黄 `#FEF9E7/#F39C12`、红 `#FADBD8/#E74C3C`）+ 24px/600 数值 + 12px 灰标签。四张一行，`gap:16px`。
- **状态徽章族**：12px 圆角胶囊，6 组语义色（见 §2）。类型标签 `type-chat/code/rag` 用同一组色的 4px 小方角版本。
- **对话气泡（Agent 调试 / 对话日志）**：`radius:12px` 但在靠近头像的一角收成 4px（用户 `border-bottom-right-radius:4px`，AI `border-bottom-left-radius:4px`）——这个「尾巴」是气泡识别的关键。用户侧暖金底白字、AI 侧 `#F0F2F5` 底墨蓝字；头像 32px 圆形，用户=暖金、AI=冷蓝。宽度上限 85–90%，用户右对齐。
- **角色-权限矩阵（`v9`）**：分组行 `#FAFBFC` 底跨列（Agent（8）/知识库（13）…），权限编码列等宽、三列角色居中，✔ 用 `#1ABC9C` 600、`—` 用 `#D5DBE3`。**矩阵是这套系统里唯一居中对齐的数据区**，其余一律左对齐。
- **角色卡**：白卡 + 右上角 20px/600 焦糖橙权限计数（后缀 11px 灰「权限」）+ 编码 chips（`#F5F6FA` 底等宽）+ `#FEF9E7` 暖底脚注（`#B05C2A`）承载裁定说明。
- **Mock 横幅 `.mock-banner`**：暖白底 + 暖描边 + `⚠️` 图标 + 13.5px 正文，置于未实现页面的内容区顶部。它把「这块是演示」写进界面本身，而不是藏在文档里。
- **图表占位 `.chart-placeholder`**：`#FAFBFC` 底 + `1px dashed #D5DBE3`，居中灰字 + 暖金关键词——图表尚未接上时的既定占位样式。

## 5. Layout Principles

### Grid & Structure

- 骨架：`flex` 双栏 = **固定 240px 侧栏 + 弹性内容区**；内容区再分为 60px 固定头部 + 可滚动 content（`padding:28px`）。
- 网格全部用 CSS Grid：`.grid4`（KPI，4 列）、`.grid3`（索引卡、角色卡）、`.section`（2fr:1fr 的主次双栏）、`.section-grid`（1fr:1fr）、`.grid2`（表单两列）。
- 列间距一律 16px；卡片内距 20px 或 20/22px。
- 断点（原型内联，desktop-first）：`1200px` → `.section` 塌为单列；`1100px` → `.grid3` 塌为单列；`1000px` → `.grid2`/`.section-grid` 塌为单列。侧栏在原型中**不做响应式收放**——它被假定为桌面控制台常驻。
- 内容区无 `max-width` 上限，随窗口伸展（原型索引页除外，用 `padding:48px 8%`）。

### Whitespace Strategy

基准栅格 **4px**，实际取值为 4 / 8 / 12 / 16 / 20 / 24 / 28 / 36（gap 的频次集中在 10px 与 12px，说明控件间距偏好 10–12px 一档）。主要留白：页面 28px、卡片 20px、章节间 16–24px、字段间 16px、按钮内 20px（水平）对 38px 高度。**留白策略是「外部宽、内部紧」**：页面四周松，卡片与表格内部紧，以便一屏容纳更多行。

### Alignment & Visual Balance

左对齐是默认律：表格、表单、卡片头、面包屑全部左对齐；只有权限矩阵的角色列、分页、以及空态（`text-align:center`，56px 上下内距）居中。视觉重量分布是「左重右轻」——深色侧栏压住左侧，右侧内容区以白与灰铺开。图标一律走 16–22px 的着色盒或 emoji（原型用 emoji 占位，实现时应替换为图标库，见 §6/§7）。文字与数据无图片资产：全站零位图，只有品牌方块与头像用渐变。

### Responsive Behavior & Touch

原型是**桌面优先**的运营后台，只处理列塌缩，不处理侧栏收起、不做移动端布局，触控目标偏小（图标按钮 30×30、分页 32×32、输入 38px）。若要做平板/触控版本，需要把图标按钮与分页提到 ≥40×40、给侧栏加收起态（抽屉化）——这是设计缺口，不是现状。`prefers-reduced-motion` 在原型中未处理（Vue 侧 `global.css` 已处理），实现时应补齐。

## 6. Design System Notes for Stitch Generation

### Language to Use

生成新界面时用这类描述：**「深色墨蓝侧栏的企业级运营控制台，近白画布上的白卡与发丝线表格，暖金到焦糖橙的渐变只用于主操作与焦点，冷蓝标记系统状态，信息密集、无投影、圆角 8–12px」**。避免「modern / clean / minimal」这类空词——这套界面的密度和描边策略恰恰不是 minimal。需要表达氛围时，说「像一张排好的运营报表」「暖色是你的动作、冷色是系统的状态」。

界面文案为简体中文（`lang="zh-CN"`），权限编码、字段名、API 路径保持英文原样。

### Color References

- 主色 **暖金** `#EFA47F`，渐变终点 **焦糖橙** `#E67E22`
- 侧栏 **深墨蓝** `#2C3E50`，其 hover 层 `#3A4D62`
- 画布 **雾面灰蓝** `#F5F6FA`，卡片 **纸白** `#FFFFFF`，次级底 `#FAFBFC`
- 描边 `#E8ECF1`（卡片）/ `#D5DBE3`（输入）
- 文字 `#2C3E50` / `#5D6D7E` / `#7F8C8D` / `#95A5A6`
- 状态 成功 `#1ABC9C`、已发布 `#3498DB`、草稿 `#F39C12`、危险 `#E74C3C`

### Component Prompts

1. 「企业级 Agent 列表页：240px 深墨蓝侧栏（当前项以 `#3A4D62` 底提亮，无指示条），白底表格 8–9 列，表头 `#FAFBFC` 12px/600 不换行，行 hover `#FAFBFC`；状态用 12px 圆角胶囊徽章（运行中=青绿 `#1ABC9C` on `#E8F8F5`，已发布=冷蓝 on `#EBF5FB`，草稿=琥珀 on `#FEF9E7`）；右上主按钮为暖金→焦糖橙渐变并内嵌等宽权限徽章 `🔒 agent:create`；行尾 30×30 无边框图标按钮，删除为描边红而非实心红。」
2. 「右侧详情抽屉：520–640px 宽，`right` 位移 0.3s ease 滑入，56px 头部，抽屉内 Tab 选中项文字转暖金并加 2px 暖金下划线；只读 JSON 配置块用 `#FAFBFC` 底等宽 12.5px；底部取消（描边）+ 保存（渐变）。」
3. 「权限矩阵页：白卡内跨列分组行 `#FAFBFC`，权限编码列等宽 12.5px，三个角色列居中，✔ 用 `#1ABC9C` 半粗、无权限用 `#D5DBE3` 破折号；顶部三张角色卡右上角显示 20px 焦糖橙权限计数（56 / 44 / 12），卡内暖底脚注写裁定说明。」

### Incremental Iteration

- **改颜色先改语义，别改 hex**：状态色必须成对使用（字色 + 低饱和底），单独调字色会破坏徽章可读性。
- **不要给卡片加阴影**：这套系统的层次来自描边与底色差。要强调某卡，改用暖金描边 + `translateY(-2px)`（索引卡的 hover 即为范式）。
- **新增按钮一律走四变体之一**（primary 渐变 / secondary 描边 / ghost 透明 / danger 描边红），不要出现实心红或实心蓝按钮。
- **每个新页面必须同步侧栏**：原型里侧栏在 `v1`–`v9` 逐页复制（AGENTS.md 约定），新增页面要同时补 `index.html` 卡片与各页导航。
- **需权限的入口一律 `perm-btn` + `data-perm`**，编码必须取自说明书 §5.5 的 56 个；无权限隐藏而非禁用。
- **后端未实现的模块保留 `.mock-banner`**（`v7`/`v8`/`v9` 的四节），接上真实接口后移除横幅。
- 迭代顺序建议：先补 §7 的 token 统一，再把 emoji 图标换成图标库，最后做平板/触控的触控目标与侧栏收起。

## 7. Token 分歧与实现状态（必须正视的技术债）

同一 worktree 里存在**两套视觉定义**，它们近似但不同。这是当前最大的设计风险：

| 维度 | `docs/ui/` 原型（本文基线） | `app-vue/src/styles/global.css` | 平台真实前端（说明书 §6.1，不在本 worktree） |
|---|---|---|---|
| 载体 | 10 个自包含 HTML，样式逐页复制 | CSS 自定义属性 `--c-*`（真 token） | React 19 + Tailwind v4 + Shadcn/Radix |
| 主色/侧栏 | 侧栏 `#2C3E50` 深色 | `--c-primary:#2C3E50` + `--c-primary-deep:#22303F` | 白底 `w-64` 侧栏 + `blue-500` 强调（说明书 §13.4 明示分歧） |
| 强调 | `#EFA47F → #E67E22` 渐变 | `--c-accent:#EFA47F` / `--c-accent-deep:#E67E22`（同值） | 未记录 |
| 状态色 | `#1ABC9C`/`#F39C12`/`#E74C3C`/`#3498DB` | `#27AE60`/`#F2994A`/`#EB5757`/`#56CCF2`（**不同**） | 未记录 |
| 卡片半径 | 卡片 12px、按钮/输入 8px（4 / 6 / 8 / 10 / 12 / 14 分层） | Vue 侧收敛中（owner 裁定 2026-12-25，方案 A 以原型为准、前缀统一 `--rc-*`）：`.modal-box` 12px 与 `.login-card` 14px 分属 `--rc-radius-lg` / `--rc-radius-xl`，与 token 刻度一致，无冲突（已核实 code 工作区 `global.css` 第 374 / 406 行） | Shadcn 默认 |
| 卡片阴影 | **无阴影**（层次靠 `#E8ECF1` 发丝描边 + 底色差；阴影仅限抽屉 / 登录卡 / 索引卡 hover） | `.card` 挂 `--shadow: 0 1px 3px rgba(44,62,80,.06), 0 4px 14px rgba(44,62,80,.06)` 双层投影（**不同**） | 未记录 |
| Token 命名 | `--rc-*`（tokens.css） | `--c-*`（global.css）——**前缀不同**，收敛时须先统一命名，否则两侧文档互相指不到对方 | 未记录 |
| 字体栈 | PingFang SC, Microsoft YaHei | + Segoe UI（多一层） | 未记录 |
| 动画 | `transition:.15s/.2s`、抽屉 `.3s` | `--ease: cubic-bezier(0.16,1,0.3,1)` + 骨架屏 shimmer + 路由 fade + toast 动画 | 未记录 |
| 无障碍 | 无 `prefers-reduced-motion` | 有（199 行） | 未记录 |

结论与建议：

1. **`app-vue/src/styles/global.css` 是本 worktree 里唯一成体系的 token 源**（`--sidebar-w`、`--c-*`、`--radius`、`--shadow`、`--ease`），且比原型多出了骨架屏 shimmer、路由 fade、modal/toast 进入动画、`prefers-reduced-motion`、toast、分页 current 态、空态等**原型没有的组件态**。本文的组件章节已并入这些状态。
2. **状态色、卡片半径与阴影必须一并收敛，且先统一 token 前缀（`--rc-*` vs `--c-*`）**。**owner 裁定（2026-12-25）：方案 A，以 `docs/ui` 原型为准**——状态色取原型值（`#1ABC9C` / `#F39C12` / `#E74C3C` / `#3498DB`，更饱和、对比更高，适合密集徽章）；卡片半径 12px；阴影策略「只有浮起来的东西才有影」；前缀统一 `--rc-*`，Vue 侧 `global.css` 直接改名引用、不加映射层。Vue 侧收敛由 code 工作区 worker 执行，完成后与本文 YAML 互检。
3. **`app-vue` 目前不是可运行的前端**：`src/main.ts` 导入 `./router`，但 `src/router/` 不存在；`src/` 下无 `pages/`、无布局组件。也就是说 Vue 侧只落地了 token、权限定义（`services/permissions/defs.ts` 的 56 编码，与说明书 §5.5 一致）、权限 store（`store.ts`）与 `v-perm` 指令（`directives/perm.ts`）。想让它承接本设计系统，缺的是 router + DashboardLayout + 各模块页面。
4. **与平台真实前端（React + Tailwind，白侧栏 + blue-500）的分歧不在本期统一**（说明书 §13.4 已声明）。如果后续要统一，需同时改这份 DESIGN.md 的 YAML 与原型/React 两侧——三者必须一起改。

## 8. 组件清单（提取自原型，可作为实现待办）

| 组件 | 原型类名 | 出现页 | 关键值 |
|---|---|---|---|
| 侧栏 / 品牌区 / 分组 / 用户区 | `.sidebar .brand .nav-item .nav-group .user-bar` | v1–v9 | 240px · 56px · 8px radius |
| 页头 + 面包屑 | `.header .breadcrumb` | v1–v9 | 60px · 20px/600 |
| 工具栏 + 搜索框 | `.toolbar .search-box` | v2–v9 | 38px · max-width 360px |
| 按钮四变体 + 图标按钮 + 分页 | `.btn-*` `.ops` `.pagination` | v2–v9 | 38px · 30×30 · 32×32 |
| 表格容器 | `.table-wrap` `table` | v2–v9 | radius 12 · 13px |
| 状态徽章 / 类型标签 / 能力标签 | `.badge-*` `.type-*` `.capability-tag` `.tag` | v1–v9 | 11.5px · radius 12 / 4 |
| 卡片 / KPI 卡 / 角色卡 / 面板 | `.card` `.kpi` `.role-card` `.panel` | v1 v8 v9 | radius 12 · 48×48 图标盒 |
| Tab（页级 + 抽屉内） | `.tabs .tab` `.drawer-tabs .drawer-tab` | v3 v5 v7 v8 v2 | 2px 暖金下划线 |
| 抽屉 + 遮罩 | `.drawer` `.overlay` | v2 v3 v5 v7 | 520/560/600/640px |
| 弹窗 + 确认弹窗 | `.modal .modal-box` | v2 v3 v5 v9 | max-width 480px |
| 表单字段 / 两列 / checkbox 列表 | `.field` `.field-row` `.grid2` `.checkbox-list` | v2 v3 v5 v9 | 38px 控件 · 16px 间距 |
| JSON 编辑器 / 测试结果 / Trace | `.json-editor` `.test-result` `.trace-item` | v2 v3 v5 v7 | monospace 12.5px · `#FAFBFC` |
| 上传区（含 drag 态） | `.upload-area` | v5 | 2px dashed · hover 变暖 |
| 文档条目 / 分段条目 / 检索结果 | `.doc-item` `.segment-item` `.retrieval-item` | v5 | 暖金分数列 |
| 对话气泡 + 输入区 | `.msg .bubble .chat-*` `.trace-btn` | v2 v7 | 12px + 4px 尾角 |
| 告警列表 | `.alarm-list .alarm-item .alarm-dot` | v1 | 8px 圆点 高/中/低 |
| 权限矩阵 | `.matrix` `.ok` `.no` | v9 | 分组行 · 居中三列 |
| 权限徽章 / 权限按钮 | `.perm-tag` `.perm-btn[data-perm]` | v2–v9 | 等宽 10–10.5px · 隐藏而非禁用 |
| Mock 横幅 / 图表占位 / 空态 | `.mock-banner` `.chart-placeholder` `.empty` | v7 v8 v9 / v1 v8 | 暖白底 · dashed 占位 |
| 骨架屏 / toast / 路由 fade | `.skeleton` `.toast` `.fade-*` | 仅 `app-vue/global.css` | shimmer 1.4s · `--ease` |

## 9. 交付说明

- 本文由 **源码** 提取（未渲染页面、未使用浏览器计算样式），所有色值/字号/圆角/间距均可回溯到 `docs/ui/*.html` 的 `<style>` 块与 `app-vue/src/styles/global.css`。文件路径与类名在 §8 逐条给出，便于核对。
- 覆盖范围：10 页原型 + Vue 全局样式。**未覆盖**：平台真实 React 前端（不在本 worktree）、`app/docs/` 下的 13 份前端设计文档（不在本 worktree）。
- 未从源码观察到的维度（**未编造**）：暗色模式、真实图表配色、图标库、hover/focus 之外的状态（拖拽仅 `v5` 有）、移动端布局、无障碍对比度审计结果。
- 配套文档：`docs/design/ui/README.md`（本目录索引）、`docs/design/ui/SCREENS.md`（逐页界面规格）。
- 本次未上传到 Stitch：本仓库无 `.mcp.json`，Stitch MCP 未配置，也没有目标 `projectId`。DESIGN.md 已按 `stitch::extract-design-md` 的格式写好 YAML frontmatter，随时可直接交给 `stitch::manage-design-system` 注册。若要上传，需先配置 Stitch MCP 并给出 project id（或新建 Canvas 项目）。
