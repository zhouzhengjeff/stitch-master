# 设计系统 Stitch 接入指南

## 学习目标

- 理解如何把 `docs/design/ui/tokens.css` 的 token 用 YAML 导入 Stitch
- 掌握 `stitch::manage-design-system` 注册设计系统的完整流程
- 知道如何使用 `stitch::generate-design` 生成新页面，确保与原型一致

## 背景

融创Agent平台的设计系统包含：

- 颜色、圆角、阴影、间距、排版 9 类 token
- 按钮、卡片、表单、表格、抽屉、弹窗 7 类组件
- 10 页原型（v0-v9）的页面级设计

原型已在 `docs/ui/*.html` 中完成交付，设计文档在 `docs/design/ui/`。下面的步骤将这些设计以 **Stitch 可识别的 YAML** 形式导入，后续可在 Stitch 中直接生成与之一致的 Figma 设计稿。

## 分步操作

### 1. 准备 token YAML

以下是从 `tokens.css` 提取的核心 token（收敛后版）。保存为 `stitch-tokens.yaml`：

```yaml
# ===== 颜色 =====
colors:
  primary: '#2C3E50'
  onPrimary: '#FFFFFF'
  secondary: '#EFA47F'
  onSecondary: '#FFFFFF'
  surface: '#FFFFFF'
  onSurface: '#2C3E50'
  background: '#F5F6FA'
  border: '#E8ECF1'
  success: '#1ABC9C'
  warning: '#F39C12'
  danger: '#E74C3C'
  info: '#3498DB'

# ===== 圆角 =====
radius:
  xs: 4px
  sm: 6px
  DEFAULT: 8px
  md: 10px
  lg: 12px
  xl: 14px
  full: 9999px

# ===== 阴影 =====
shadows:
  none: none
  cardHover: '0 6px 18px rgba(239,164,127,.18)'
  btnHover: '0 4px 14px rgba(230,126,34,.35)'
  drawer: '-4px 0 24px rgba(44,62,80,.12)'
  modal: '0 24px 60px rgba(20,30,40,.3)'
  toast: '0 8px 24px rgba(20,30,40,.25)'
  login: '0 8px 30px rgba(44,62,80,.1)'

# ===== 边距 =====
spacing:
  xs: 4px
  sm: 8px
  md: 12px
  lg: 16px
  xl: 20px
  '2xl': 24px
  '3xl': 28px
```

### 2. 创建或更新设计系统

在 Stitch 界面：

1. 进入 **Design System** → **Manage Systems**
2. 点击 **Create System** 或 **Import**
3. 粘贴上述 YAML，项目名建议为 `rongchuang-agent-platform`
4. 保存后可在 Systems 页面看到完整 token 清单

### 3. 生成页面设计

#### 方式一：文本提示（推荐）

```text
深色墨蓝侧栏的企业级运营控制台，240px固定宽度，#2C3E50为侧栏底色。内容区用纸白卡片（12px圆角、无阴影、发丝线描边），暖金渐变（#EFA47F → #E67E22）只用于主操作按钮和焦点，冷蓝#3498DB标记系统状态。表单控件38px，权限按钮用类名perm-btn+data-perm属性控制隐藏。
```

#### 方式二：上传原型

1. 在 Stitch 创建 Screen
2. 上传 `docs/ui/v1_dashboard.html` 或其他页面 HTML
3. 选择 **Extract design**，系统会自动识别组件与 token

### 4. 验证与更新

- 生成的设计稿中，**右侧 Token 面板**应显示自定义的 `--rc-*` 值
- 若出现默认 token，说明导入不完整，检查 YAML 语法或重新导入
- 每新增一页原型，都建议更新 index.html 卡片与侧栏链接同步

## 关键概念

| 概念 | 说明 |
|---|---|
| Design System | 统一的 token + 组件风格，所有页面基于其生成 |
| Token | 颜色/圆角/阴影等变量，前端 `var(--rc-*)` 调用，Stitch 用 `colors.primary` 对应 |
| Modal Shadow | 弹窗阴影在本系统是特殊例外（浮着的东西才有影），不走卡片阴影逻辑 |
| 前缀收敛 | 必须把 `--c-*` 收敛到 `--rc-*`，保持设计文档与代码侧 token 一致 |

## 常见误区

1. **“卡片原型是 12px，Vue 代码写了 10px”**  
   这是收敛前的差异。收敛后卡片必须用 `--rc-radius-lg: 12px`，不要随意改小。

2. **“阴影可以改成更抢眼的”**  
   本系统的阴影策略是「克制：只有浮起来的东西才有影」。修改阴影意味着改变整体的层次感，需owner决策。

3. **“把 token 前缀从 `--rc-*` 换成自己的”**  
   为了与设计文档保持一致，坚持用 `--rc-*`。若一定要改，同步更新 `tokens.css`、`DESIGN.md`、前端 `global.css`。

4. **“上传原型到 Stitch 后就完事了”**  
   上传后要检查 **Tokens 面板** 是否正确映射；若发现 token 缺失，回头更新 YAML 再重新导入。

## 验收标准

- [ ] `stitch-tokens.yaml` 通过 Stitch **Design System → Import** 成功
- [ ] 导入后，Tokens 列表包含 `primary`, `secondary`, `surface`, `background`, `radius.*`, `shadows.*`
- [ ] 生成的任意页面，卡片圆角为 12px、阴影为 none、按钮 hover 投影为橙色
- [ ] 新的页面（如 `v10_newFeature`）生成后，侧栏 240px、内距 28px、卡片无阴影
- [ ] index.html 卡片的「76 条路由 / 56 个权限」文字同步更新（若路由/权限数量变更）

---

**参考文件**：

- `docs/design/ui/tokens.css` — 最终 token 定义
- `docs/design/ui/DESIGN.md` — 设计系统完整描述
- `docs/design/ui/SCREENS.md` — 逐页实现要点
- `docs/design/ui/BOUNDARIES.md` — 验收边界清单