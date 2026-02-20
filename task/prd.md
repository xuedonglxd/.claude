# 产品需求文档 (PRD)

## 项目概述

### 项目名称
OOBT_TEAM - Out-of-Box-Thinking Team (v0.1)

### 项目描述
一款多智能体协同的全功能助手软件，通过跨平台桌面应用提供企业级 AI 对话能力。v0.1 版本聚焦核心对话体验，支持 Provider/模型配置、Session 管理、文件工具操作、流式交互和中断机制。

### 目标用户
- 需要本地文件操作的 AI 助手用户
- 需要切换多个 AI 模型的开发者
- 需要管理多个对话会话的专业用户

---

## Version 1.0 - 2026-02-17

### 版本概述
本版本实现核心功能，包括：
- 4 栏式界面布局（主 Tab、Session 列表、Chat 区域、Files Tab）
- Provider 和模型配置管理
- Session 创建和管理（绑定 workspace）
- AI 对话交互（流式输出、消息类型区分、中断机制）
- 文件系统工具支持（Read/Write/Edit/Bash 等）
- 数据持久化（SQLite）

---

## 功能模块

### 1. 界面布局系统

**功能描述**
提供 4 栏式布局，支持左右分栏的可收起式界面，满足用户在设置、Session 管理、对话和文件浏览之间的高效切换。

**具体功能点**

#### 1.1 主 Tab 栏（最左侧竖条）
- 描述：垂直布局的主导航栏，包含 Session 入口和设置入口
- 前端页面：主窗口最左侧固定宽度竖条（约 60px）
- 交互流程：
  1. 顶部显示 Session 图标按钮
  2. 底部显示设置图标按钮
  3. 点击按钮切换右侧内容区域
  4. 当前激活的 Tab 有高亮状态
- 验收标准：
  - 竖条始终可见，不可收起
  - 图标清晰可辨，有 hover 和 active 状态
  - 切换响应时间 < 100ms

#### 1.2 Session 列表栏（第二栏）
- 描述：显示所有 Session 的列表，支持创建新 Session 和选择现有 Session
- 前端页面：可收起的侧边栏（默认展开，宽度约 240px）
- 交互流程：
  1. 顶部显示 "+" 按钮（创建新 Session）
  2. 下方列表展示所有 Session（按时间倒序）
  3. 点击 "+" 弹出创建对话框（选择 workspace 和模型）
  4. 点击 Session 项切换到该 Session
  5. 列表右上角有收起按钮，点击收起后显示展开按钮
- 验收标准：
  - Session 列表可滚动，最多显示 100 个 Session
  - 当前激活 Session 有高亮背景
  - 收起/展开动画流畅（< 300ms）
  - Session 显示标题（首条用户消息前 30 字符）和时间

#### 1.3 Chat 区域（第三栏，主内容区）
- 描述：核心对话区域，包含消息展示区和输入框
- 前端页面：占据中心大部分空间，自适应宽度
- 交互流程：
  1. 上方：消息展示区（可滚动）
  2. 下方：输入框区域（可调整高度）
  3. 输入框右侧按钮根据状态显示"发送"或"中断"
  4. 用户输入后点击发送按钮或 Cmd/Ctrl+Enter 发送
  5. AI 回复时流式渲染，按钮变为"中断"
- 验收标准：
  - 消息区自动滚动到最新消息
  - 输入框高度可拖拽调整（最小 60px，最大 400px）
  - 发送/中断按钮状态切换准确
  - 空输入时发送按钮禁用

#### 1.4 Files Tab 区域（第四栏，最右侧）
- 描述：展示当前 Session 绑定的 workspace 文件树
- 前端页面：固定宽度侧边栏（约 280px），包含 Tab 标签头
- 交互流程：
  1. Tab 头显示 "Files" 标签（v0.1 仅此一个）
  2. 下方展示文件树（默认 1 级深度）
  3. 文件夹有展开/收起按钮，点击展开下一级
  4. AI 执行文件操作后自动刷新文件树
- 验收标准：
  - 文件树可滚动
  - 文件夹/文件图标清晰区分
  - 刷新动作无明显闪烁
  - 不支持点击文件查看内容（v0.1 纯浏览）

**UI 设计要求**

- **主 Tab 栏**
  - 布局：垂直 flex，顶部 Session 图标，底部设置图标
  - 关键元素：图标尺寸 32x32px，padding 上下 16px
  - 交互：hover 时背景色加深，active 时有左侧蓝色竖线标记
  - 状态：默认、hover、active 三种视觉状态

- **Session 列表栏**
  - 布局：垂直 flex，顶部固定 + 按钮，下方滚动列表
  - 关键元素：
    - 创建按钮：全宽，高度 48px，蓝色背景
    - Session 项：高度 72px，显示标题（14px 加粗）、时间（12px 灰色）、模型名称（12px）
  - 交互：hover 时背景色变化，点击切换 Session，收起按钮在右上角（×图标）
  - 状态：收起时宽度变为 0，展开按钮浮动在主内容区左侧边缘

- **Chat 区域**
  - 布局：垂直 flex，消息区占满剩余空间，输入框固定底部
  - 关键元素：
    - 消息区：padding 24px，消息间距 16px
    - 输入框：border 1px 灰色，圆角 8px，padding 12px，右侧按钮 48x48px
  - 交互：拖拽分隔线调整输入框高度，滚动消息区时自动隐藏输入框焦点
  - 状态：输入框聚焦时 border 变蓝色

- **Files Tab 区域**
  - 布局：顶部 Tab 头（40px 高），下方文件树区域
  - 关键元素：
    - Tab 头：灰色背景，当前 Tab 白色底
    - 文件树：每层缩进 16px，文件夹/文件图标 16x16px，名称 13px
  - 交互：点击文件夹展开图标（> 变为 ∨），刷新时显示加载动画
  - 状态：文件树节点有 hover 背景色

**数据需求**
- Session 数据：id, title, workspace_path, model_id, created_at, updated_at
- UI 状态：session_list_collapsed (boolean), input_height (number)

**业务规则**
- Session 列表默认展开
- 新创建的 Session 自动切换为当前激活 Session
- 切换 Session 时清空 Chat 区域并加载新 Session 的消息历史

**边界情况**
- 无 Session 时：Chat 区域显示空状态提示"创建新对话开始"
- Session 列表为空时：仅显示 + 按钮
- Files Tab 在未选择 workspace 时显示空状态

---

### 2. Provider 和模型配置管理

**功能描述**
支持用户配置 AI Provider（v0.1 仅支持 OpenRouter），添加和管理多个 AI 模型，为每个模型配置参数（名称、温度、max_tokens）。

**具体功能点**

#### 2.1 Provider 配置
- 描述：配置 OpenRouter Provider 的基本信息
- 前端页面：设置页面 > Providers 标签页
- 交互流程：
  1. 点击主 Tab 栏的设置按钮
  2. 进入 Providers 配置页面
  3. 点击 "Add Provider" 按钮
  4. 弹出配置表单：Provider Name (文本), Base URL (文本，预填 OpenRouter 默认值), API Key (密码框)
  5. 填写后点击保存
  6. 列表显示已配置的 Provider（名称、Base URL 可见，API Key 显示为 ****）
  7. 点击编辑可修改配置（API Key 可重新输入但不显示原值）
- 验收标准：
  - 保存后 API Key 不可查看，仅可重新输入
  - Base URL 预填 `https://openrouter.ai/api/v1`
  - 表单验证：Name 必填，API Key 必填，Base URL 必填且格式正确
  - 删除 Provider 前需确认（如有关联模型则提示）

#### 2.2 模型配置
- 描述：为 Provider 添加多个模型，配置模型参数
- 前端页面：设置页面 > Providers 标签页 > 选中 Provider 后显示模型列表
- 交互流程：
  1. 在 Provider 列表中选中一个 Provider
  2. 右侧显示该 Provider 的模型列表
  3. 点击 "Add Model" 按钮
  4. 弹出配置表单：Model Name (文本), Temperature (滑块 0-2，默认 1), Max Tokens (数字输入，默认 4096)
  5. 保存后模型出现在列表中
  6. 点击模型可编辑参数
  7. 点击删除按钮可删除模型（需确认）
- 验收标准：
  - Temperature 滑块精度 0.1，显示当前值
  - Max Tokens 输入范围 1-200000，步长 1
  - 模型列表显示：名称、温度、max_tokens
  - 至少有一个模型才能创建 Session

**UI 设计要求**

- **Providers 配置页面**
  - 布局：左右分栏，左侧 Provider 列表（30%），右侧模型列表（70%）
  - 关键元素：
    - Provider 列表项：高度 64px，显示名称（16px 加粗）、Base URL（12px 灰色）
    - Add Provider 按钮：蓝色，位于列表顶部
  - 交互：选中 Provider 时左侧高亮，右侧加载模型列表
  - 状态：Provider 列表为空时显示空状态提示

- **模型配置表单**
  - 布局：垂直表单，每个字段占一行
  - 关键元素：
    - Model Name 输入框：宽度 100%
    - Temperature 滑块：宽度 100%，显示刻度和当前值
    - Max Tokens 输入框：宽度 200px，右对齐
  - 交互：滑块拖动实时显示数值，输入框失焦时验证
  - 状态：表单底部有保存和取消按钮

**数据需求**
- Provider 表：id, name, base_url, api_key_encrypted, created_at, updated_at
- Model 表：id, provider_id, name, temperature, max_tokens, created_at, updated_at

**业务规则**
- v0.1 仅支持 OpenRouter，UI 不显示 Provider 类型选择
- API Key 使用简单加密存储（非明文），前端不可读取原值
- 删除 Provider 时级联删除关联的所有模型

**边界情况**
- Provider 列表为空时：右侧显示空状态"请先添加 Provider"
- 模型列表为空时：显示"暂无模型，点击添加"
- 保存失败时：显示错误提示并保留表单内容

---

### 3. Session 创建和管理

**功能描述**
支持创建新对话 Session，每个 Session 绑定一个 workspace（本地文件夹）和一个模型，创建后 workspace 不可修改，模型可切换。

**具体功能点**

#### 3.1 创建 Session
- 描述：通过选择 workspace 和模型创建新对话
- 前端页面：Session 列表栏顶部 + 按钮 → 弹出创建对话框
- 交互流程：
  1. 点击 Session 列表顶部 + 按钮
  2. 弹出创建对话框
  3. 第一步：选择 Workspace（点击按钮弹出系统文件夹选择器）
  4. 第二步：选择模型（下拉列表，显示所有已配置模型）
  5. 点击创建按钮
  6. 创建成功后自动切换到新 Session，Chat 区域为空，Files Tab 显示 workspace 文件树
- 验收标准：
  - Workspace 必须是本地有效文件夹路径
  - 模型必须选择（不可为空）
  - 创建成功后对话框关闭，Session 出现在列表顶部
  - Session 标题默认为 "新对话"（首条消息发送后更新为消息前 30 字符）

#### 3.2 切换 Session
- 描述：在 Session 列表中点击切换到不同 Session
- 前端页面：Session 列表栏
- 交互流程：
  1. 在 Session 列表中点击某个 Session 项
  2. 加载该 Session 的消息历史到 Chat 区域
  3. Files Tab 切换到该 Session 的 workspace 文件树
  4. 输入框清空并重置高度
- 验收标准：
  - 切换时有加载状态提示（如消息数超过 50 条）
  - 消息历史完整加载（包含所有 thinking/answer/tool_use/tool_result）
  - 当前 Session 在列表中高亮

#### 3.3 Session 内切换模型
- 描述：在 Chat 区域顶部切换当前 Session 使用的模型
- 前端页面：Chat 区域顶部导航栏
- 交互流程：
  1. Chat 区域顶部显示当前模型名称（点击可展开下拉菜单）
  2. 下拉菜单列出所有已配置模型
  3. 点击选择新模型
  4. 后续对话使用新模型（历史消息不变）
- 验收标准：
  - 切换模型后立即生效
  - 模型名称实时更新
  - 切换操作记录在 Session 配置中

**UI 设计要求**

- **创建对话框**
  - 布局：垂直表单，标题 + 两个字段 + 按钮组
  - 关键元素：
    - 对话框宽度 480px，居中显示
    - Workspace 字段：文本框（只读）+ 选择按钮
    - 模型字段：下拉选择框，显示模型名称和温度
    - 按钮组：取消（灰色）、创建（蓝色）
  - 交互：选择 workspace 后文本框显示完整路径，hover 时 tooltip 显示路径
  - 状态：未选择 workspace 或模型时创建按钮禁用

- **Chat 顶部导航栏**
  - 布局：水平 flex，左侧模型名称，右侧操作按钮（v0.1 暂无）
  - 关键元素：
    - 模型下拉框：显示当前模型名称，点击展开列表
    - 高度 56px，border-bottom 1px 灰色
  - 交互：点击模型名称展开下拉菜单，选择后收起
  - 状态：下拉菜单悬浮在内容区上方，最多显示 10 个模型（可滚动）

**数据需求**
- Session 表：id, title, workspace_path, current_model_id, created_at, updated_at, loop_id
- Session 标题在首条用户消息发送后自动生成

**业务规则**
- Workspace 路径必须是绝对路径
- Session 创建后 workspace_path 不可修改
- Session 可切换模型，但需在已配置模型范围内
- Session 删除不删除 workspace 中的文件

**边界情况**
- 选择无权限访问的文件夹时：提示错误并要求重新选择
- 模型列表为空时：创建对话框提示"请先配置模型"
- Session 数超过 100 时：列表仅显示最近 100 个（可搜索功能留待后续版本）

---

### 4. AI 对话交互系统

**功能描述**
支持用户与 AI 进行流式对话，区分显示不同消息类型（thinking/answer/tool_use/tool_result），支持 Markdown 渲染、代码高亮，提供中断机制。

**具体功能点**

#### 4.1 发送用户消息
- 描述：用户在输入框输入文本并发送
- 前端页面：Chat 区域输入框
- 交互流程：
  1. 用户在输入框输入文本
  2. 点击发送按钮或按 Cmd/Ctrl+Enter
  3. 输入框内容清空
  4. 用户消息立即出现在消息区（右对齐）
  5. 发送按钮变为中断按钮（禁用状态消失）
  6. AI 开始响应
- 验收标准：
  - 空消息不可发送
  - 发送后输入框立即清空并失焦
  - 用户消息显示发送时间（HH:mm）
  - 消息支持多行文本（保留换行）

#### 4.2 接收 AI 消息（流式渲染）
- 描述：AI 返回消息分为 thinking、answer、tool_use、tool_result 四种类型，分别渲染
- 前端页面：Chat 区域消息列表（左对齐）
- 交互流程：
  1. AI 开始响应时创建新消息容器
  2. 根据消息类型渲染不同组件（详见下方）
  3. 流式接收内容时实时更新组件
  4. 消息完成后自动滚动到底部
  5. 中断按钮恢复为发送按钮
- 验收标准：
  - 流式渲染延迟 < 50ms（视觉上连贯）
  - 消息类型识别准确
  - 滚动行为平滑

#### 4.3 Thinking 消息渲染
- 描述：AI 的思考过程内容
- UI 设计：
  - 处理中：自动展开，显示流式文本（斜体，灰色）
  - 完成后：自动折叠，显示 "Thinking..." 标签（点击可展开/收起）
  - 折叠状态显示图标（> 箭头）
- 交互：点击折叠区域展开/收起内容
- 验收标准：
  - 流式更新时内容逐字显示
  - 完成后自动折叠，动画时长 200ms
  - 展开后显示完整思考内容

#### 4.4 Answer 消息渲染
- 描述：AI 的最终回复内容
- UI 设计：
  - 完整 Markdown 渲染（支持标题、列表、表格、代码块）
  - 代码块使用语法高亮（基于语言标识）
  - 行内代码使用等宽字体和浅灰背景
  - 流式输出时逐字符显示
- 交互：代码块右上角有复制按钮
- 验收标准：
  - Markdown 渲染准确（表格对齐、列表缩进）
  - 代码高亮支持常见语言（JavaScript, Python, TypeScript, Bash 等）
  - 复制按钮点击后显示"已复制"提示

#### 4.5 Tool Use 消息渲染
- 描述：AI 调用工具的请求
- UI 设计：
  - 显示工具名称（加粗）+ 参数摘要（灰色，单行省略）
  - 默认折叠，点击展开显示完整参数 JSON（格式化，语法高亮）
  - 工具图标在左侧（根据工具类型显示不同图标）
- 交互：点击展开/收起参数详情
- 验收标准：
  - 参数摘要不超过 60 字符，超出显示 "..."
  - 展开后 JSON 格式化美观，缩进 2 空格
  - 支持的工具图标：Read（文件图标）, Write（编辑图标）, Bash（终端图标）等

#### 4.6 Tool Result 消息渲染
- 描述：工具执行的返回结果
- UI 设计：
  - 显示工具名称 + "Result" 标签
  - 内容区域使用等宽字体（模拟终端输出）
  - 超长内容时组件最大高度为屏幕高度的 60%，内部可滚动
  - 右上角有复制按钮
- 交互：内容区域可滚动，复制按钮复制全部内容
- 验收标准：
  - 内容保留原始格式（空格、换行）
  - 滚动条样式美观
  - 最大高度限制准确（约大半屏幕）

#### 4.7 中断机制
- 描述：用户在 AI 响应过程中点击中断按钮
- 前端页面：Chat 区域输入框右侧中断按钮
- 交互流程：
  1. AI 响应中时发送按钮显示为"中断"（红色）
  2. 用户点击中断按钮
  3. 按钮立即禁用并显示"正在中断..."
  4. 后端收到中断信号，设置标志位
  5. 当前 loop 尽快结束，已输出内容保留
  6. 消息末尾显示 "[已中断]" 标记（灰色，斜体）
  7. 按钮恢复为"发送"状态
  8. 用户可继续输入新消息
- 验收标准：
  - 点击中断后按钮立即响应（< 50ms）
  - 中断标记位置准确（最后一条消息末尾）
  - 中断后已输出内容完整保留
  - 正在执行的工具调用不产生副作用

**UI 设计要求**

- **用户消息样式**
  - 布局：右对齐，最大宽度 70%，白色背景，圆角 8px，padding 12px
  - 关键元素：文本 14px，时间戳 12px 灰色在底部
  - 交互：无交互
  - 状态：无状态变化

- **AI 消息样式**
  - 布局：左对齐，最大宽度 70%，浅蓝背景，圆角 8px，padding 12px
  - 关键元素：
    - Thinking：灰色斜体，折叠时显示 "> Thinking..."
    - Answer：黑色正常字体，Markdown 渲染
    - Tool Use：工具图标 16x16px + 工具名（加粗）+ 参数摘要（灰色）
    - Tool Result：等宽字体，浅灰背景，内边距 8px
  - 交互：thinking/tool_use 可点击展开/收起
  - 状态：展开/折叠状态有动画过渡

- **中断按钮**
  - 布局：输入框右侧，48x48px 圆形按钮
  - 关键元素：
    - 发送状态：蓝色背景，发送图标（箭头）
    - 中断状态：红色背景，停止图标（正方形）
    - 禁用状态：灰色背景，不可点击
  - 交互：hover 时背景色加深，点击后立即禁用
  - 状态：发送 / 中断 / 正在中断 三种状态

**数据需求**
- Message 表：id (ULID), session_id, role (user/assistant), content (JSON), created_at
- Message Content 结构：
  ```json
  [
    { "type": "user_query", "text": "..." },
    { "type": "thinking", "text": "..." },
    { "type": "answer", "text": "..." },
    { "type": "tool_use", "name": "Read", "parameters": {...} },
    { "type": "tool_result", "tool_use_id": "...", "result": "..." }
  ]
  ```
- Loop ID：每个 Session 有当前活跃的 loop_id，用于中断竞争处理

**业务规则**
- 每个用户消息对应一个 role=user 的 Message
- 每个 AI 响应对应一个 role=assistant 的 Message（可包含多个 content part）
- Thinking 和 Answer 支持流式渲染
- Tool Use 和 Tool Result 成对出现
- 中断后的消息仍需持久化（在 finally 块中）

**边界情况**
- 网络中断时：显示错误提示，消息标记为失败，可重试
- 中断后用户立即发送新消息：旧 loop 放弃持久化（loop id 不匹配）
- AI 返回空 answer：显示"[无回复]"占位符
- Tool Result 超长（> 10000 字符）：截断显示，提供"查看完整结果"按钮

---

### 5. 文件工具系统

**功能描述**
支持 AI 调用文件操作工具（Read, Write, Edit, Bash），所有操作限制在 Session 的 workspace 范围内，确保安全性。

**具体功能点**

#### 5.1 支持的工具列表
- Read：读取文件内容
- Write：写入文件（覆盖或创建）
- Edit：编辑文件（字符串替换）
- Bash：执行 Bash 命令（需要时，可选支持 Glob/Grep/ListDir）

#### 5.2 工具调用流程
- 描述：AI 根据对话需求调用工具
- 前端页面：Chat 区域显示 Tool Use 和 Tool Result
- 交互流程：
  1. AI 决定调用工具（如 Read 文件）
  2. 前端接收到 tool_use 消息，渲染工具卡片
  3. 后端执行工具（在 workspace 范围内）
  4. 工具返回结果
  5. 前端接收到 tool_result 消息，渲染结果卡片
  6. AI 继续下一步（可能再次调用工具或返回 answer）
- 验收标准：
  - 工具调用顺序准确（先 tool_use 后 tool_result）
  - 工具执行在 workspace 范围内（路径验证）
  - 工具失败时返回错误信息（不中断整个对话）

#### 5.3 Workspace 安全限制
- 描述：所有文件操作必须在 Session 绑定的 workspace 内
- 前端页面：无 UI，后端逻辑
- 交互流程：
  1. 工具执行前验证路径
  2. 将相对路径解析为绝对路径
  3. 检查绝对路径是否在 workspace 内
  4. 不在范围内则拒绝执行并返回错误
- 验收标准：
  - 路径验证准确（防止 ../ 等绕过）
  - 错误提示清晰（"路径超出 workspace 范围"）
  - Read/Write/Edit/Bash 均受此限制

#### 5.4 Files Tab 自动刷新
- 描述：AI 执行文件增删改操作后自动刷新 Files Tab
- 前端页面：Files Tab 文件树
- 交互流程：
  1. 后端执行 Write/Edit/Bash 等修改文件的工具
  2. 工具执行成功后发送刷新事件
  3. 前端接收事件，重新请求 workspace 文件树
  4. 文件树更新（保留当前展开状态）
- 验收标准：
  - 刷新延迟 < 500ms
  - 保留用户已展开的文件夹状态
  - 新增文件高亮显示（持续 2 秒）

**UI 设计要求**
- 参考"4.5 Tool Use 消息渲染"和"4.6 Tool Result 消息渲染"

**数据需求**
- Tool Use 和 Tool Result 作为 Message Content 的一部分存储
- 无需单独表

**业务规则**
- Bash 工具执行超时时间为 30 秒
- Read 工具单次最多读取 1MB 文件
- Write/Edit 操作前备份原文件（v0.1 暂不实现，留待后续）

**边界情况**
- 文件不存在时：Read 返回错误，Write 创建新文件
- 文件无权限时：返回权限错误
- Bash 命令执行失败：返回 stderr 内容
- Workspace 文件树请求失败：显示错误占位符

---

### 6. 数据持久化系统

**功能描述**
使用 SQLite 数据库存储所有配置信息（Provider, Model）、Session 数据和消息历史，确保应用重启后数据不丢失。

**具体功能点**

#### 6.1 数据库表设计
- **providers 表**
  - id: INTEGER PRIMARY KEY
  - name: TEXT NOT NULL
  - base_url: TEXT NOT NULL
  - api_key: TEXT NOT NULL (简单加密)
  - created_at: TEXT (ISO 8601)
  - updated_at: TEXT (ISO 8601)

- **models 表**
  - id: INTEGER PRIMARY KEY
  - provider_id: INTEGER (外键 → providers.id)
  - name: TEXT NOT NULL
  - temperature: REAL (0-2)
  - max_tokens: INTEGER
  - created_at: TEXT
  - updated_at: TEXT

- **sessions 表**
  - id: TEXT PRIMARY KEY (ULID)
  - title: TEXT
  - workspace_path: TEXT NOT NULL
  - current_model_id: INTEGER (外键 → models.id)
  - loop_id: TEXT (当前活跃的 loop id)
  - created_at: TEXT
  - updated_at: TEXT

- **messages 表**
  - id: TEXT PRIMARY KEY (ULID)
  - session_id: TEXT (外键 → sessions.id)
  - role: TEXT (user/assistant)
  - content: TEXT (JSON 数组)
  - created_at: TEXT

#### 6.2 消息持久化机制
- 描述：每个 iteration 结束时将内存中的消息 upsert 到数据库
- 交互流程：
  1. Agent loop 开始时从数据库读取 session 的所有消息
  2. Loop 执行中在内存中记录新消息和更新（upsert 逻辑）
  3. Iteration 结束时（finally 块）检查 loop_id 是否仍为活跃
  4. 是则将内存中的消息 flush 到数据库，否则放弃
- 验收标准：
  - 每个 iteration 必定执行持久化（在 finally 块）
  - 中断后的消息仍能保存
  - Loop id 竞争时旧 loop 放弃持久化

#### 6.3 数据库迁移策略
- 描述：应用启动时检查数据库版本并执行迁移
- 交互流程：
  1. 应用启动时读取数据库 schema_version
  2. 对比代码中的最新版本
  3. 版本不一致则执行迁移 SQL
  4. 迁移成功后更新 schema_version
- 验收标准：
  - 迁移失败时应用拒绝启动并提示错误
  - 支持从 v1 → v2 的向前迁移（v0.1 为 v1）

**数据需求**
- SQLite 数据库文件路径：`{用户数据目录}/oobt_team/data.db`
- 数据库版本记录表：schema_migrations (version, applied_at)

**业务规则**
- 消息 content 为 JSON 数组，支持多个 part
- ULID 用于 session_id 和 message_id，确保时间排序
- 外键约束启用，级联删除

**边界情况**
- 数据库文件损坏：提示用户并尝试恢复（备份机制留待后续）
- 磁盘空间不足：提示错误并建议清理旧 Session
- 并发写入冲突：使用事务和锁机制避免

---

### 7. 日志系统

**功能描述**
提供完整的前后端日志记录，便于开发和调试，日志不在 UI 中显示，仅供 Claude Code 等工具查看。

**具体功能点**

#### 7.1 前端日志
- 描述：记录前端关键操作和错误
- 日志级别：DEBUG, INFO, WARN, ERROR
- 日志内容：
  - UI 交互事件（点击按钮、切换 Session）
  - API 请求和响应（记录 URL、状态码、耗时）
  - 错误堆栈（捕获未处理的异常）
- 输出位置：控制台 + 本地日志文件 `{用户数据目录}/oobt_team/logs/frontend.log`
- 验收标准：
  - 日志格式统一（时间戳 + 级别 + 消息）
  - 每日日志文件轮转（保留最近 7 天）
  - 敏感信息脱敏（API Key 不记录）

#### 7.2 后端日志
- 描述：记录后端业务逻辑和系统事件
- 日志级别：DEBUG, INFO, WARN, ERROR
- 日志内容：
  - HTTP 请求日志（路径、方法、IP、耗时）
  - 数据库操作日志（SQL 查询、耗时）
  - 工具调用日志（工具名、参数、结果、耗时）
  - Agent loop 状态日志（iteration 开始/结束、loop_id）
  - 错误和异常堆栈
- 输出位置：控制台 + 本地日志文件 `{用户数据目录}/oobt_team/logs/backend.log`
- 验收标准：
  - 日志格式统一（时间戳 + 级别 + 请求 ID + 消息）
  - 每日日志文件轮转（保留最近 7 天）
  - 错误日志包含完整堆栈

**数据需求**
- 日志文件路径：`{用户数据目录}/oobt_team/logs/`
- 日志轮转策略：每日或文件大小超过 50MB

**业务规则**
- 生产模式下默认 INFO 级别，开发模式下 DEBUG 级别
- 日志文件自动压缩（保留 .log 和 .log.gz）

**边界情况**
- 日志目录无写权限：提示错误并降级到仅控制台输出
- 磁盘空间不足：停止写入日志文件并告警

---

## 非功能需求

### 性能要求
- 应用启动时间 < 3 秒（冷启动）
- Session 切换响应时间 < 500ms（消息数 < 100）
- 流式渲染延迟 < 50ms（视觉连贯）
- 文件树加载时间 < 1 秒（文件数 < 1000）

### 安全要求
- API Key 使用简单对称加密存储（v0.1 使用 AES-256）
- 文件操作严格限制在 workspace 范围内
- Bash 工具执行前过滤危险命令（rm -rf /, dd 等，v0.1 仅警告提示）

### 可用性要求
- 界面响应式设计，支持 1280x720 及以上分辨率
- 所有操作有明确的成功/失败反馈
- 错误提示清晰易懂（避免技术术语）

### 兼容性要求
- 操作系统：macOS 12+, Windows 10+, Linux (Ubuntu 20.04+)
- 支持 HiDPI 屏幕（缩放自适应）

---

## 功能优先级

### 高优先级（P0）
- 界面 4 栏布局
- Provider 和模型配置（OpenRouter）
- Session 创建和切换
- 基本对话交互（用户消息、AI answer）
- 文件工具（Read, Write, Bash）
- 数据持久化（SQLite）
- 中断机制

### 中优先级（P1）
- Thinking/Tool Use/Tool Result 消息渲染
- Files Tab 文件树展示和刷新
- Session 内切换模型
- Markdown 完整渲染（代码高亮）
- 日志系统
- Edit 工具

### 低优先级（P2）
- Session 删除功能
- Provider/模型删除功能
- 输入框高度调整记忆（跨 Session）
- 错误重试机制

---

## 技术约束

### 前端技术栈
- 框架：Electron + React（或 Tauri + React，优先 Electron）
- UI 组件库：Ant Design
- 状态管理：React Context + Hooks（v0.1 无需 Redux）
- Markdown 渲染：react-markdown + rehype-highlight
- 代码高亮：highlight.js

### 后端技术栈
- 语言：TypeScript
- 运行时：Node.js 18+
- Web 框架：Express（轻量级）
- 数据库：SQLite3（better-sqlite3）
- AI SDK：OpenAI SDK（兼容 OpenRouter）

### 开发工具
- 包管理器：pnpm
- 构建工具：Vite（前端）, esbuild（后端）
- 代码规范：ESLint + Prettier
- 版本控制：Git

---

## 后续版本规划

### Version 0.2
- 支持更多 Provider（Anthropic, OpenAI）
- Session 搜索和过滤
- 消息导出（Markdown 格式）
- 工具调用历史查看

### Version 1.0
- 子 Agent 支持（Subagents 模式）
- 多 Agent 协同（Swarm 模式）
- 插件系统（自定义工具）
- Langfuse 集成

---

**文档状态**: 待确认
**创建时间**: 2026-02-17
**创建者**: PRD Agent
**版本**: 1.0

---

## Version 2.0 - 2026-02-19

### 版本概述

v0.2 在 v0.1 已完成功能基础上，针对以下两个方向进行迭代：

1. **System Prompt 通用化**：将当前 Claude Code CLI 风格的系统提示词改为通用 AI agent 助手风格，使应用能够以通用智能助手姿态与用户协作，不再预设"代码工具"定位。
2. **Memory Compaction（记忆压缩）**：引入自动记忆压缩机制，当对话 token 用量接近模型上限时，调用 LLM 生成历史摘要，将摘要持久化并在后续对话中替代已覆盖的历史消息，确保长对话不超出模型上下文窗口。

本版本不新增任何 UI 页面，变更集中在后端逻辑和数据库 schema。

---

### 功能模块

#### F1. System Prompt 通用化

**功能描述**

将 v0.1 中为 Claude Code CLI 定制的系统提示词（包含专属工具描述、CLI 操作风格指令等）替换为通用 AI agent 助手风格的系统提示词。新的系统提示词应：

- 以"通用智能助手"定位介绍自身
- 描述可用工具（文件读写、Bash 命令等）的一般性用途
- 采用协作式、对话式语气，而非 CLI 命令执行风格
- 不包含针对 Claude Code 专属工作流的指令（如 compact、特定 CLAUDE.md 处理逻辑等）

**具体功能点**

##### F1.1 替换系统提示词内容

- 描述：在后端 Agent Loop 初始化时，改用通用助手风格的 system prompt
- 涉及位置：主进程后端的 Agent 服务层（system prompt 构建逻辑）
- 变更内容：
  1. 移除所有 Claude Code CLI 专属指令和工具引用
  2. 新系统提示词包含以下部分：
     - 角色定位：通用 AI 助手，可协助用户完成各类任务（文件操作、代码分析、信息查询等）
     - 工具说明：简洁描述 Read/Write/Edit/Bash 工具的一般用途，无 CLI 专属限定语
     - 工作空间说明：说明当前 workspace 路径，工具操作限制在此范围内
     - 行为原则：诚实、有帮助、安全（不执行破坏性操作）
  3. workspace 路径动态注入（每个 Session 有独立 workspace）
- 验收标准：
  - 发给 LLM 的 system message 不包含任何 "claude code"、"CLI" 等 CLI 专属关键词
  - AI 在对话中以通用助手姿态回答，不主动表现为 CLI 工具
  - 工具调用行为不受影响（仍能正确调用 Read/Write/Bash 等工具）
  - 不同 Session 的 workspace 路径正确注入到 system prompt 中

**UI 设计要求**

无 UI 变更，此为纯后端修改。

**数据需求**

无新增数据库字段，system prompt 为运行时构建的字符串，不持久化。

**业务规则**

- System prompt 在每个 Agent Loop 启动时构建，将当前 Session 的 workspace_path 动态注入
- 新的 system prompt 格式应结构清晰，分为"角色"、"可用工具"、"约束"三个部分
- 字符数控制在合理范围内（建议 1000 字符以内），避免占用过多 token

**边界情况**

- workspace_path 为空时：system prompt 中省略 workspace 相关描述，工具调用仍正常但路径验证以当前工作目录为准

---

#### F2. Memory Compaction（记忆压缩）

**功能描述**

当一个 Session 的历史消息累积 token 用量达到当前模型 max_tokens 配置的 60% 时，自动触发记忆压缩：调用 LLM 对历史消息生成一段结构化摘要（summary），将摘要及其覆盖的消息范围持久化到数据库，并在后续对话构建 LLM 消息序列时，用摘要替代已覆盖的旧消息（保留最近若干条以确保逻辑连贯），使实际发送给 LLM 的 token 总量始终低于模型上限。

**具体功能点**

##### F2.1 Token 用量估算

- 描述：在每次 Agent Loop iteration 开始构建 LLM 消息序列后，估算本次请求的 token 总量（system prompt + 消息序列）
- 涉及位置：后端消息构建层（build messages 逻辑）
- 交互流程：
  1. 读取当前 Session 的历史消息，构建消息序列（含 summary 插入逻辑，见 F2.3）
  2. 估算 token 数：采用字符数 / 4 的近似方法（或使用 tiktoken 精确计算），得到估算 token 总量
  3. 对比当前模型的 max_tokens 配置
  4. 若估算 token 超过 max_tokens 的 60%，触发 compaction（见 F2.2）
  5. Compaction 完成后，重新构建消息序列并继续 iteration
- 验收标准：
  - Token 估算误差在 20% 以内（近似方法可接受）
  - 触发阈值为 max_tokens * 0.6，可通过配置调整
  - 触发 compaction 时在日志中记录：当前 token 估算值、max_tokens、触发原因

##### F2.2 调用 LLM 生成 Summary

- 描述：触发 compaction 时，调用当前 Session 使用的 LLM，对需要被压缩的历史消息生成结构化摘要
- 涉及位置：后端 Agent 服务层（新增 compaction 子流程）
- 交互流程：
  1. 确定需要被压缩的消息范围：当前 Session 最早到最近一条 summary 之后的所有消息（若无 summary，则从第一条消息开始），目标是压缩其中较旧的部分（保留最近 3 条消息不压缩，确保逻辑连贯）
  2. 构造压缩请求：将需压缩的消息内容作为输入，配合专用的压缩 prompt（指示 LLM 生成结构化摘要，涵盖：对话目标、已完成的主要操作、关键发现/决策、未完成事项）
  3. 调用 LLM（使用与当前 Session 相同的模型），获取 summary 文本
  4. 将 summary 和覆盖的消息范围持久化（见 F2.4）
  5. 返回新生成的 summary 对象
- 验收标准：
  - Summary 内容结构化，可读性强（不只是原文拼接）
  - 压缩请求本身的 prompt 不超过模型 max_tokens 的 40%（避免压缩请求自身超限）
  - Compaction 调用完成后，日志记录压缩消息范围（起止 message id）、summary 字数
  - Compaction 失败（LLM 调用错误）时：记录错误日志，跳过本次压缩，继续正常 iteration（不崩溃）

##### F2.3 消息序列构建（引入 Summary）

- 描述：构建发送给 LLM 的消息序列时，若存在有效 summary，将其作为 system reminder 插入消息序列开头，并省略已被覆盖的旧消息（保留最近若干条）
- 涉及位置：后端消息构建层（每次 iteration 读取并构建 LLM 消息序列）
- 交互流程：
  1. 读取当前 Session 的最新 summary（若有）
  2. 读取 summary 覆盖的消息 ID 范围（covered_message_ids）
  3. 从数据库读取所有历史消息，按创建时间排序
  4. 省略策略：若前 m 条消息已被 summary 覆盖，则实际发送时省略第 1 至 m-3 条（即保留覆盖范围内最后 3 条消息），确保对话逻辑连贯
  5. 在消息序列最前面（system prompt 之后、第一条历史消息之前）插入一条 user 角色的 summary reminder，内容格式为：
     ```
     [System Reminder - Memory Summary]
     以下是本对话前段的摘要，帮助你了解对话背景：
     {summary_text}
     ```
  6. 继续拼接保留的历史消息（从 m-3 条开始）
  7. 返回最终消息序列
- 验收标准：
  - 有 summary 时，LLM 收到的消息序列中第一条非 system 消息为 summary reminder
  - 被省略的消息不出现在发送给 LLM 的序列中
  - 保留最后 3 条被覆盖消息（或全部覆盖消息数 < 3 时全部保留）
  - 无 summary 时，消息序列与 v0.1 完全一致（无回归）

##### F2.4 Summary 持久化

- 描述：将生成的 summary 及覆盖的消息范围存入数据库，支持后续查询
- 涉及位置：后端数据库层（新增 summaries 表）
- 数据结构：见"数据需求"部分
- 交互流程：
  1. Compaction 完成后，将以下数据写入 summaries 表：
     - session_id：当前 Session ID
     - covered_start_message_id：被压缩的第一条消息 ID
     - covered_end_message_id：被压缩的最后一条消息 ID
     - summary_text：LLM 生成的摘要文本
     - created_at：压缩发生时间
  2. 同一 Session 可有多条 summary 记录（随着对话继续增长而多次触发）
  3. 构建消息序列时取该 Session 最新的一条 summary（最后创建）
- 验收标准：
  - Summary 成功写入数据库后，日志确认写入行数 = 1
  - 数据库中可查询到 session_id 对应的所有 summary 记录
  - 数据库 schema 版本号从 v1 升至 v2（触发 migration）

##### F2.5 安全保障：多轮压缩

- 描述：压缩后若 token 用量仍超过阈值，再次触发压缩，直至 token 用量低于阈值或无法继续压缩
- 涉及位置：后端 Agent 服务层（compaction 循环逻辑）
- 交互流程：
  1. 第一次 compaction 完成后，重新估算 token 用量
  2. 若仍超过 max_tokens * 0.6，检查是否还有可压缩空间（当前 summary 之后的消息数 > 3）
  3. 若有可压缩空间，再次触发 compaction（基于上一次 compaction 的结果继续压缩更旧的内容）
  4. 若无可压缩空间（消息极少），但仍超限：截断最旧的消息（从消息序列中移除，不删除数据库记录），记录 WARN 日志
  5. 循环至 token 用量 < max_tokens * 0.9（留出 10% 余量用于本次请求的输出）
- 验收标准：
  - 极端情况下（超长单条消息），系统不崩溃，以 WARN 日志记录截断事件
  - 多轮压缩循环不超过 5 次（防止无限循环），超过时强制截断并告警
  - 每次循环后 token 估算值有所下降（可测）

**UI 设计要求**

Memory Compaction 为纯后端后台行为，无 UI 变更。用户无感知，压缩过程不显示 loading 状态，不中断对话流。

以下为日志可观测性要求（方便调试）：

- 触发 compaction 时：`[Compaction] Triggered. Session: {id}, estimated tokens: {n}, max_tokens: {m}, threshold: {m*0.6}`
- 压缩完成时：`[Compaction] Done. Covered messages: {start_id} to {end_id}. Summary length: {chars} chars.`
- 多轮压缩时：`[Compaction] Round {n}: re-estimating after compaction.`
- 失败时：`[Compaction] Failed. Error: {message}. Skipping compaction this iteration.`

**数据需求**

新增 summaries 表（数据库 schema v2）：

```sql
CREATE TABLE summaries (
  id           INTEGER PRIMARY KEY AUTOINCREMENT,
  session_id   TEXT    NOT NULL REFERENCES sessions(id) ON DELETE CASCADE,
  covered_start_message_id TEXT NOT NULL,  -- 覆盖范围起始消息 ID（ULID）
  covered_end_message_id   TEXT NOT NULL,  -- 覆盖范围结束消息 ID（ULID）
  summary_text TEXT    NOT NULL,           -- LLM 生成的摘要内容
  created_at   TEXT    NOT NULL            -- ISO 8601 时间戳
);

CREATE INDEX idx_summaries_session_id ON summaries(session_id);
```

数据库 schema 迁移：schema_version 从 1 升至 2，migration 在应用启动时自动执行。

**业务规则**

1. 触发阈值：estimated_tokens >= max_tokens * 0.6 时触发
2. Token 估算：采用 `Math.ceil(totalChars / 4)` 近似方法，其中 totalChars 为所有消息内容（含 system prompt）的字符总数
3. 压缩范围：最新 summary 之后的所有消息中，除最后 3 条外的全部消息（若无 summary，则所有消息除最后 3 条）
4. 保留消息数下限：至少保留 3 条消息不被压缩（即使消息总数 <= 3，也不触发压缩）
5. Summary 调用使用当前 Session 的模型，与正常对话使用相同的 provider/model 配置
6. Compaction 为同步阻塞操作：在当前 iteration 发送 LLM 请求之前完成，对话正常继续

**边界情况**

| 场景 | 处理方式 |
|------|---------|
| 消息总数 <= 3 条，仍超限 | 跳过压缩，直接发送，记录 WARN（极端情况，单条消息极长） |
| Compaction LLM 调用失败 | 记录 ERROR 日志，跳过本次压缩，继续正常对话 |
| 多轮压缩超过 5 次 | 强制截断最旧消息（内存层面截断，不删除数据库），记录 WARN |
| 新 Session 首条消息超限 | 不压缩，直接发送，记录 WARN（用户输入本身超长） |
| summary 写入数据库失败 | 回滚，记录 ERROR，本次 compaction 视为失败，继续正常对话 |

**验收标准（整体可测试指标）**

1. 构造一个 max_tokens=1000 的测试模型，发送若干消息使 token 估算超过 600，验证 compaction 被触发（日志可见）
2. Compaction 触发后，数据库 summaries 表中出现新记录，session_id 正确，covered 范围合理
3. 后续 iteration 构建的 LLM 消息序列中，summary reminder 出现在第一条非 system 消息位置
4. 被 summary 覆盖但保留的最后 3 条消息，仍出现在发送给 LLM 的序列中
5. 正常对话（token < 60%）时，LLM 消息序列与 v0.1 一致（无 summary 插入）
6. compaction 失败（模拟 LLM 返回错误）时，对话不崩溃，继续正常进行
7. 数据库 schema_version = 2，summaries 表存在，索引存在

---

### 用户交互变化说明

v0.2 的两个功能均为后端透明改造，用户可感知的变化：

1. **AI 对话风格变化**：AI 的初始行为和自我定位将更接近通用助手，不再出现类似"我是 Claude Code CLI"等特定工具定位描述。工具调用能力和行为不变。

2. **长对话稳定性提升**：之前长对话可能因超出模型上下文窗口而报错；v0.2 后，超长对话会自动进行后台压缩，用户无需关心，对话可持续进行。

无新增页面、无 UI 布局变化、无用户需要学习的新操作。

---

### 数据持久化变化

#### 新增 summaries 表

详见 F2.4 数据需求部分。

#### schema migration

| 版本 | 说明 |
|------|------|
| v1 | v0.1 初始 schema（providers, models, sessions, messages, schema_migrations） |
| v2 | v0.2 新增 summaries 表及索引 |

Migration SQL（v1 → v2）：

```sql
CREATE TABLE summaries (
  id           INTEGER PRIMARY KEY AUTOINCREMENT,
  session_id   TEXT    NOT NULL REFERENCES sessions(id) ON DELETE CASCADE,
  covered_start_message_id TEXT NOT NULL,
  covered_end_message_id   TEXT NOT NULL,
  summary_text TEXT    NOT NULL,
  created_at   TEXT    NOT NULL
);

CREATE INDEX idx_summaries_session_id ON summaries(session_id);
```

---

### 功能优先级

| 功能 | 优先级 | 说明 |
|------|--------|------|
| F1 System Prompt 通用化 | P0 | 影响所有新对话，改动范围小，必须先完成 |
| F2 Memory Compaction | P0 | 核心新功能，完整实现（含持久化、安全保障） |

---

### 非功能需求（v0.2 增量）

- **性能**：Compaction 调用（LLM 请求）不阻塞用户界面，在后端同步完成后再继续 Agent Loop，总耗时在同一 iteration 内，用户感知为"本次响应稍慢"（可接受）
- **可观测性**：Compaction 触发、完成、失败均有完整日志（见 UI 设计要求中的日志格式）
- **安全性**：Compaction 调用使用的 API Key 与正常对话相同，无额外风险

---

**文档状态**: 待确认
**创建时间**: 2026-02-19
**创建者**: PRD Agent
**版本**: 2.0
