# 用户需求记录

## Version 1 - 2026-02-17

### 原始需求
用户指定开发 v0.1 版本，需求来源于 `docs/req_spec_in_brief.md` 中的 v0.1 版本说明。

### 需求摘要

#### 界面（4栏布局）
1. **最左侧竖条**：主tab（session）+ 设置（provider配置：openrouter，配置name/key；每个provider可添加模型，配置模型名字、温度等参数）
2. **Session列表**（可收起）：+ 按钮创建新session，创建时选择workspace和模型。workspace不可修改，模型可在session中更改
3. **Chat区域**：对话内容 + 输入框。输入框可调整大小，右侧按钮（对话中=中断，完成后=发送）。用户消息右对齐，AI消息左对齐。thinking/answer/tool_use/tool_result不同样式，thinking和answer支持streaming
4. **多tab页面**：目前仅files tab，展示workspace下文件夹和文件，默认1级，可展开

#### 工具
- 支持主要文件读写等工具，参考claude code
- 不支持子agent相关工具

#### 技术选型
- Frontend：App形式，跨平台，现代化UI，企业级
- Backend：TypeScript
- 日志完整，方便调试，暂不需要langfuse

#### 测试要求
- 端到端验证：provider配置 → 模型配置 → 会话创建 → 对话 → 中断
- 用户将提供openrouter key进行严格验证

### 约束条件
- Agent领域开发约定见 `docs/req_spec_in_brief.md` 中相关章节
- 消息持久化、session设计、中断机制等需严格遵循文档约定

### 用户澄清（PRD 问题回复）

1. **前端技术选型**：UI 组件库选择 Ant Design
2. **对话消息展示**：
   - thinking 处理中展开，结束后自动折叠
   - tool_use 展示工具名+参数摘要，可展开
   - tool_result 超长时组件有最大高度（大半个屏幕），内部支持滚动
   - answer 需要完整 Markdown 渲染（代码高亮、表格等）
3. **工具系统**：Bash 需要支持；glob/grep/listDir 等如果可以用 bash 实现则可以不单独加
4. **Provider/模型配置**：
   - 支持自定义 base URL，openrouter 需带默认地址
   - 除温度外还需要 max_tokens
   - API key 保存后无法复制查看，可以编辑
5. **Workspace**：= 用户选择的本地文件夹路径，工具操作限制在 workspace 范围内，创建 session 时绑定，创建后不可修改
6. **数据持久化**：SQLite，配置信息也用数据库
7. **中断机制**：
   - 中断后已输出内容保留，显示"[已中断]"标记
   - 正在执行的工具调用无法产生副作用，已在内存中的消息尽量持久化
   - 遵循 loop id 机制处理竞争
8. **Files Tab**：纯浏览，不支持文件操作，AI 修改文件后自动刷新
9. **日志系统**：不需要 UI 中可查看，只给 claude code 用

### 用户要求
- 希望产品经理和架构师分别与用户探讨 v0.1 需求
- 用户已回复 PRD 澄清问题，要求继续推进到架构设计

---

## Version 2 - 2026-02-17（架构决策确认）

### 架构决策反馈

用户确认以下架构方案：

1. **桌面框架**：✅ 采用 **Electron**
2. **前后端通信**：✅ 采用 **IPC（内嵌后端）** - Electron 主进程运行 TS 后端，渲染进程运行 React
3. **工具系统沙箱**：✅ 采用 **Bash cwd + 路径验证**沙箱机制
4. **前端状态管理**：默认采用 Zustand
5. **日志策略**：默认采用 pino + 每日轮转
6. **文件监听防抖**：默认 500ms

### 中断机制详细要求

**参考 `docs/req_spec_in_brief.md` 第 97-100 行：**

1. **立即响应**：
   - 单独的事件响应中断按钮，应该立刻响应，设置标志位
   - 中断按钮应该立刻变成发送按钮

2. **Loop 尽快结束**：
   - 中断后，因为标志位被设置成了 true，之前的 loop 应该尽快结束，回收资源
   - 内存中的消息无法再更新，但 iteration 结束时候还是需要持久化

3. **竞争处理（Loop ID 机制）**：
   - 场景：用户点击了中断，持久化还没完成，用户就发起了新的对话
   - 机制：每个 agent loop 有唯一 id，保存在 session 里面
   - Loop 本身只知道自己的 id，并在持久化时判断自己还是不是这个 session 活动的 loop id
   - 如果目前 loop 的 id 已经不是这个 session 活跃 loop 的 id，则 iteration 结束时无法持久化

### 数据库 Schema Migration 要求

**参考 `docs/req_spec_in_brief.md` 第 107-108 行：**

- DB 需要更新时，app 启动自动更新数据库
- 需要实现 schema migration 机制

### 实验必须用真实key，跑全流程测试
openrouter key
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

