# 系统设计文档

## 项目信息

**项目名称**: OOBT_TEAM v0.1
**设计版本**: 1.0
**设计日期**: 2026-02-17
**PRD 版本**: 1.0

---

## 技术架构概览

### 架构图（文本描述）

```
┌─────────────────────────────────────────────────────────────┐
│                    Electron Application                      │
│                                                               │
│  ┌──────────────────────────────────────────────────────┐   │
│  │           Renderer Process (React UI)                │   │
│  │  ┌─────────────┐  ┌─────────────┐  ┌────────────┐   │   │
│  │  │   4-Panel   │  │   Zustand   │  │   React    │   │   │
│  │  │   Layout    │←→│   Stores    │←→│ Components │   │   │
│  │  │ (Ant Design)│  │             │  │            │   │   │
│  │  └─────────────┘  └─────────────┘  └────────────┘   │   │
│  └───────────────────┬──────────────────────────────────┘   │
│                      │ IPC (contextBridge)                   │
│                      ↓                                        │
│  ┌──────────────────────────────────────────────────────┐   │
│  │          Main Process (TypeScript Backend)           │   │
│  │  ┌─────────────┐  ┌─────────────┐  ┌────────────┐   │   │
│  │  │ IPC Handler │→ │   Services  │→ │  Database  │   │   │
│  │  │   (Events)  │  │  (Business  │  │  (SQLite)  │   │   │
│  │  │             │  │    Logic)   │  │            │   │   │
│  │  └─────────────┘  └─────┬───────┘  └────────────┘   │   │
│  │                          ↓                             │   │
│  │                  ┌────────────────┐                    │   │
│  │                  │  Agent Loop    │                    │   │
│  │                  │  - Stream LLM  │                    │   │
│  │                  │  - Tools       │                    │   │
│  │                  │  - Loop ID     │                    │   │
│  │                  └────────────────┘                    │   │
│  └──────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────┘
                              │
                              ↓
        ┌───────────────────────────────────────┐
        │         External Services             │
        │  - OpenRouter API (LLM Provider)      │
        │  - File System (Workspace)            │
        └───────────────────────────────────────┘
```

### 技术栈

#### 前端技术栈
- **框架**: Electron 28+ (桌面应用容器)
- **UI 框架**: React 18+
- **语言**: TypeScript 5+
- **构建工具**: Vite 5+
- **状态管理**: Zustand 4+ (轻量级状态管理)
- **UI 组件库**: Ant Design 5+ (企业级组件库)
- **样式**: CSS Modules + Ant Design 主题
- **Markdown 渲染**: react-markdown + remark-gfm
- **代码高亮**: rehype-highlight + highlight.js
- **其他库**:
  - ulid: 生成消息 ID（时间排序）
  - date-fns: 日期格式化
  - clsx: 类名拼接

#### 后端技术栈
- **运行时**: Node.js 18+ (运行在 Electron 主进程)
- **语言**: TypeScript 5+
- **IPC 框架**: Electron IPC (ipcMain/ipcRenderer)
- **数据库**: SQLite3 (better-sqlite3 库)
- **Schema Migration**: Custom migration system (启动时自动执行)
- **AI SDK**: OpenAI SDK 4+ (兼容 OpenRouter)
- **加密**: crypto-js (AES-256 加密 API Key)
- **文件监听**: chokidar 3+ (跨平台文件监听)
- **日志**: pino 8+ (高性能结构化日志)
- **其他中间件**:
  - ulid: 生成 Session/Message ID
  - abort-controller: 中断控制
  - zod: 数据验证

#### 数据库
- **类型**: SQLite3
- **选择原因**:
  - 无需独立服务器进程，嵌入式数据库
  - 跨平台兼容性好
  - 适合单用户桌面应用
  - 支持完整的 SQL 和事务
  - 文件级备份简单

#### 开发工具
- **包管理**: pnpm (高效磁盘利用)
- **代码规范**: ESLint + Prettier
- **测试框架**: Vitest (单元测试) + Playwright (E2E 测试)
- **版本控制**: Git

---

## 前端架构设计

### 目录结构

```
electron-app/
├── src/
│   ├── main/                    # Electron 主进程（后端）
│   │   ├── index.ts            # 主进程入口
│   │   ├── ipc/                # IPC 处理器
│   │   │   ├── session.ts      # Session 相关 IPC
│   │   │   ├── message.ts      # 消息相关 IPC
│   │   │   ├── config.ts       # Provider/Model 配置 IPC
│   │   │   └── file.ts         # 文件系统 IPC
│   │   ├── services/           # 业务逻辑层
│   │   │   ├── agent/          # Agent Loop 核心
│   │   │   │   ├── loop.ts     # Agent 循环逻辑
│   │   │   │   ├── stream-parser.ts  # LLM 流式解析
│   │   │   │   └── message-builder.ts # 消息构建器
│   │   │   ├── tools/          # 工具系统
│   │   │   │   ├── registry.ts # 工具注册表
│   │   │   │   ├── read.ts     # Read 工具
│   │   │   │   ├── write.ts    # Write 工具
│   │   │   │   ├── edit.ts     # Edit 工具
│   │   │   │   └── bash.ts     # Bash 工具
│   │   │   ├── session.service.ts
│   │   │   ├── message.service.ts
│   │   │   ├── config.service.ts
│   │   │   └── file.service.ts
│   │   ├── db/                 # 数据库层
│   │   │   ├── connection.ts   # 数据库连接
│   │   │   ├── migrations/     # Schema 迁移脚本
│   │   │   │   ├── 001_initial.sql
│   │   │   │   └── index.ts    # Migration 执行器
│   │   │   ├── repositories/   # 数据访问层
│   │   │   │   ├── provider.repo.ts
│   │   │   │   ├── model.repo.ts
│   │   │   │   ├── session.repo.ts
│   │   │   │   └── message.repo.ts
│   │   │   └── schema.ts       # 类型定义
│   │   ├── utils/
│   │   │   ├── logger.ts       # 日志工具
│   │   │   ├── crypto.ts       # 加密工具
│   │   │   └── path-validator.ts # 路径验证
│   │   └── types/              # 类型定义
│   │       ├── ipc.ts          # IPC 事件类型
│   │       ├── message.ts      # 消息类型
│   │       └── tool.ts         # 工具类型
│   │
│   └── renderer/                # Electron 渲染进程（前端）
│       ├── src/
│       │   ├── App.tsx         # 根组件
│       │   ├── components/     # 组件
│       │   │   ├── layout/
│       │   │   │   ├── MainTabBar.tsx        # 主 Tab 栏
│       │   │   │   ├── SessionList.tsx       # Session 列表
│       │   │   │   ├── ChatArea.tsx          # Chat 区域
│       │   │   │   └── FilesPanel.tsx        # Files Tab
│       │   │   ├── chat/
│       │   │   │   ├── MessageList.tsx       # 消息列表
│       │   │   │   ├── MessageInput.tsx      # 输入框
│       │   │   │   ├── UserMessage.tsx       # 用户消息
│       │   │   │   ├── AssistantMessage.tsx  # AI 消息
│       │   │   │   ├── ThinkingPart.tsx      # Thinking 组件
│       │   │   │   ├── AnswerPart.tsx        # Answer 组件（Markdown）
│       │   │   │   ├── ToolUsePart.tsx       # Tool Use 组件
│       │   │   │   └── ToolResultPart.tsx    # Tool Result 组件
│       │   │   ├── settings/
│       │   │   │   ├── SettingsPage.tsx      # 设置页面
│       │   │   │   ├── ProviderList.tsx      # Provider 列表
│       │   │   │   ├── ProviderForm.tsx      # Provider 表单
│       │   │   │   ├── ModelList.tsx         # 模型列表
│       │   │   │   └── ModelForm.tsx         # 模型表单
│       │   │   └── common/
│       │   │       ├── FileTree.tsx          # 文件树组件
│       │   │       ├── CodeBlock.tsx         # 代码块组件
│       │   │       └── LoadingSpinner.tsx    # 加载动画
│       │   ├── stores/          # Zustand 状态管理
│       │   │   ├── session.store.ts   # Session 状态
│       │   │   ├── message.store.ts   # 消息状态
│       │   │   ├── config.store.ts    # 配置状态
│       │   │   └── ui.store.ts        # UI 状态
│       │   ├── hooks/           # 自定义 Hooks
│       │   │   ├── useIpc.ts          # IPC 通信 Hook
│       │   │   ├── useSession.ts      # Session Hook
│       │   │   ├── useMessage.ts      # 消息 Hook
│       │   │   └── useStreamMessage.ts # 流式消息 Hook
│       │   ├── services/        # API 调用（IPC 封装）
│       │   │   ├── ipc.service.ts     # IPC 基础服务
│       │   │   ├── session.api.ts
│       │   │   ├── message.api.ts
│       │   │   ├── config.api.ts
│       │   │   └── file.api.ts
│       │   ├── types/           # 类型定义
│       │   │   ├── session.ts
│       │   │   ├── message.ts
│       │   │   ├── config.ts
│       │   │   └── ui.ts
│       │   ├── utils/           # 工具函数
│       │   │   ├── format.ts          # 格式化工具
│       │   │   ├── markdown.ts        # Markdown 配置
│       │   │   └── logger.ts          # 前端日志
│       │   └── styles/          # 样式文件
│       │       ├── global.css
│       │       └── theme.css
│       ├── index.html
│       ├── vite.config.ts
│       └── package.json
│
├── logs/                        # 日志目录（运行时生成）
├── package.json
├── tsconfig.json
└── electron-builder.yml         # 打包配置
```

### 核心模块

#### 1. IPC 通信设计

**通信协议**:
- 使用 Electron 的 `contextBridge` 暴露安全的 IPC API
- 双向通信：Renderer → Main (invoke)，Main → Renderer (send)
- 事件命名规范：`模块:操作` (如 `session:create`, `message:stream`)

**主要 IPC 频道**:

| 频道名称 | 方向 | 说明 |
|---------|------|------|
| `session:list` | Invoke | 获取 Session 列表 |
| `session:create` | Invoke | 创建新 Session |
| `session:switch` | Invoke | 切换 Session |
| `session:update-model` | Invoke | 更新 Session 模型 |
| `message:list` | Invoke | 获取消息列表 |
| `message:send` | Invoke | 发送用户消息（启动 Agent Loop） |
| `message:stream` | Send (Main→Renderer) | 流式消息更新 |
| `message:interrupt` | Invoke | 中断当前 Loop |
| `config:get-providers` | Invoke | 获取 Provider 列表 |
| `config:save-provider` | Invoke | 保存 Provider |
| `config:get-models` | Invoke | 获取模型列表 |
| `config:save-model` | Invoke | 保存模型 |
| `file:get-tree` | Invoke | 获取文件树 |
| `file:watch-change` | Send (Main→Renderer) | 文件变更通知 |

**IPC 数据格式**:

```typescript
// Request (Renderer → Main)
interface IpcRequest<T = unknown> {
  id: string;           // 请求 ID
  channel: string;      // 频道名称
  data: T;              // 请求数据
}

// Response (Main → Renderer)
interface IpcResponse<T = unknown> {
  id: string;           // 对应请求 ID
  success: boolean;     // 是否成功
  data?: T;             // 响应数据
  error?: {
    code: string;
    message: string;
  };
}

// Stream Event (Main → Renderer)
interface StreamEvent {
  sessionId: string;
  messageId: string;
  partSeq: number;
  componentSeq: number;
  partType: 'thinking' | 'answer' | 'tool_use' | 'tool_result';
  content: unknown;
  isComplete: boolean;  // 该 part 是否完成
}
```

#### 2. 状态管理设计

**Zustand Stores**:

```typescript
// session.store.ts
interface SessionStore {
  sessions: Session[];
  currentSessionId: string | null;
  isSessionListCollapsed: boolean;

  // Actions
  loadSessions: () => Promise<void>;
  createSession: (workspace: string, modelId: number) => Promise<void>;
  switchSession: (sessionId: string) => Promise<void>;
  updateSessionModel: (modelId: number) => Promise<void>;
  toggleSessionList: () => void;
}

// message.store.ts
interface MessageStore {
  messages: Record<string, Message[]>;  // sessionId → messages
  streamingMessageId: string | null;

  // Actions
  loadMessages: (sessionId: string) => Promise<void>;
  sendMessage: (text: string) => Promise<void>;
  updateStreamMessage: (event: StreamEvent) => void;
  interrupt: () => Promise<void>;
}

// config.store.ts
interface ConfigStore {
  providers: Provider[];
  models: Model[];
  selectedProviderId: number | null;

  // Actions
  loadProviders: () => Promise<void>;
  loadModels: (providerId: number) => Promise<void>;
  saveProvider: (data: ProviderInput) => Promise<void>;
  saveModel: (data: ModelInput) => Promise<void>;
}

// ui.store.ts
interface UiStore {
  currentMainTab: 'session' | 'settings';
  inputHeight: number;

  // Actions
  setMainTab: (tab: 'session' | 'settings') => void;
  setInputHeight: (height: number) => void;
}
```

#### 3. 组件设计原则

- **UI 组件**: 无状态，接收 props，纯展示（如 `CodeBlock`, `FileTree`）
- **容器组件**: 连接 Zustand store，处理业务逻辑（如 `ChatArea`, `SessionList`）
- **页面组件**: 组合多个组件，处理路由（如 `App`, `SettingsPage`）
- **自定义 Hooks**: 复用逻辑（如 `useStreamMessage` 处理流式更新）

#### 4. 流式消息处理

**前端接收流式消息的机制**:

```typescript
// 在 useStreamMessage Hook 中
useEffect(() => {
  const unsubscribe = window.electron.on('message:stream', (event: StreamEvent) => {
    const { sessionId, messageId, partSeq, componentSeq, partType, content, isComplete } = event;

    // Upsert 逻辑：更新或创建 message part
    messageStore.updateStreamMessage(event);

    // 自动滚动到底部
    if (isComplete) {
      chatAreaRef.current?.scrollToBottom();
    }
  });

  return () => unsubscribe();
}, []);
```

**消息组件的 Upsert 渲染**:

- 每个消息有唯一 ID (ULID)
- 每个 part 有 `partSeq` (0-based)
- 每个 UI component 有 `componentSeq` (0-based)
- React 使用 `key={messageId}-${partSeq}-${componentSeq}` 确保稳定性
- 内容更新时组件自动重渲染（Zustand 触发）

---

## 后端架构设计

### 分层架构

```
IPC Handler (IPC 事件处理)
    ↓ 接收请求，参数验证
Service Layer (业务逻辑层)
    ↓ 执行业务逻辑，调用 Repository
Repository Layer (数据访问层)
    ↓ 数据库 CRUD 操作
Database (SQLite)
    ↓ 数据持久化
```

### 核心服务

#### 1. Agent Loop 服务

**职责**: 管理 AI 对话的完整生命周期（发送消息 → LLM 响应 → 工具调用 → 持久化）

**核心逻辑**:

```typescript
class AgentLoop {
  private loopId: string;
  private abortController: AbortController;
  private inMemoryMessages: MessagePart[] = [];

  constructor(
    private sessionId: string,
    private sessionService: SessionService,
    private messageService: MessageService,
    private toolRegistry: ToolRegistry,
    private logger: Logger
  ) {
    this.loopId = ulid();
    this.abortController = new AbortController();
  }

  async run(userQuery: string): Promise<void> {
    // 1. 注册此 loop 为 session 的活跃 loop
    await this.sessionService.updateLoopId(this.sessionId, this.loopId);

    // 2. 加载 session 配置和历史消息
    const session = await this.sessionService.getById(this.sessionId);
    const history = await this.messageService.getBySessionId(this.sessionId);

    // 3. 构建 LLM 请求消息（history + user query）
    const messages = this.buildMessages(history, userQuery);

    try {
      // 4. 执行 Agent Loop（最多 MAX_ITERATIONS 次）
      for (let iteration = 0; iteration < MAX_ITERATIONS; iteration++) {
        // 检查是否中断
        if (this.abortController.signal.aborted) {
          this.logger.info('Loop interrupted', { loopId: this.loopId, iteration });
          break;
        }

        // 5. 调用 LLM（流式）
        const response = await this.callLLM(messages, session.currentModel, {
          signal: this.abortController.signal
        });

        // 6. 解析流式响应（thinking, answer, tool_use）
        await this.processStream(response);

        // 7. 如果有工具调用，执行工具
        const toolCalls = this.inMemoryMessages.filter(p => p.type === 'tool_use');
        if (toolCalls.length > 0) {
          await this.executeTools(toolCalls, session.workspacePath);

          // 构建下一轮消息（添加 tool_result）
          messages.push(...this.buildToolResultMessages());
        } else {
          // 无工具调用，循环结束
          break;
        }
      }
    } catch (error) {
      this.logger.error('Loop error', { loopId: this.loopId, error });
      // 记录错误消息
      this.inMemoryMessages.push({
        type: 'answer',
        content: `[错误] ${error.message}`
      });
    } finally {
      // 8. 持久化消息（检查 loop id）
      await this.flushMessages();
    }
  }

  private async processStream(stream: AsyncIterable<string>): Promise<void> {
    const parser = new StreamParser();

    for await (const chunk of stream) {
      // 检查中断
      if (this.abortController.signal.aborted) break;

      // 解析 chunk（可能产生多个 part）
      const parts = parser.parse(chunk);

      for (const part of parts) {
        // 记录到内存
        this.inMemoryMessages.push(part);

        // 发送流式事件到前端
        this.emitStreamEvent(part);
      }
    }
  }

  private async executeTools(toolCalls: ToolUsePart[], workspacePath: string): Promise<void> {
    for (const toolCall of toolCalls) {
      try {
        const tool = this.toolRegistry.get(toolCall.name);
        const result = await tool.execute(toolCall.parameters, {
          workspacePath,
          abortSignal: this.abortController.signal
        });

        this.inMemoryMessages.push({
          type: 'tool_result',
          toolUseId: toolCall.id,
          result
        });

        this.emitStreamEvent({ type: 'tool_result', toolUseId: toolCall.id, result });
      } catch (error) {
        this.inMemoryMessages.push({
          type: 'tool_result',
          toolUseId: toolCall.id,
          result: { error: error.message }
        });
      }
    }
  }

  private async flushMessages(): Promise<void> {
    // 检查此 loop 是否仍为活跃 loop
    const session = await this.sessionService.getById(this.sessionId);

    if (session.loopId !== this.loopId) {
      this.logger.warn('Loop ID mismatch, skip persistence', {
        currentLoopId: this.loopId,
        sessionLoopId: session.loopId
      });
      return;
    }

    // 将内存中的消息持久化
    await this.messageService.upsertMessages(this.sessionId, this.inMemoryMessages);
    this.logger.info('Messages persisted', { loopId: this.loopId, count: this.inMemoryMessages.length });
  }

  interrupt(): void {
    this.abortController.abort();
    this.logger.info('Loop interrupting', { loopId: this.loopId });
  }
}
```

#### 2. 工具系统

**工具注册表**:

```typescript
interface Tool {
  name: string;
  description: string;
  inputSchema: JSONSchema;
  execute(params: unknown, context: ToolContext): Promise<ToolResult>;
}

interface ToolContext {
  workspacePath: string;
  abortSignal: AbortSignal;
}

class ToolRegistry {
  private tools = new Map<string, Tool>();

  register(tool: Tool): void {
    this.tools.set(tool.name, tool);
  }

  get(name: string): Tool {
    const tool = this.tools.get(name);
    if (!tool) throw new Error(`Tool not found: ${name}`);
    return tool;
  }

  listAll(): ToolDefinition[] {
    return Array.from(this.tools.values()).map(t => ({
      name: t.name,
      description: t.description,
      inputSchema: t.inputSchema
    }));
  }
}
```

**工具实现（以 Bash 为例）**:

```typescript
class BashTool implements Tool {
  name = 'Bash';
  description = 'Execute bash commands in the workspace directory';
  inputSchema = {
    type: 'object',
    properties: {
      command: { type: 'string', description: 'Bash command to execute' },
      timeout: { type: 'number', default: 30000 }
    },
    required: ['command']
  };

  async execute(params: { command: string; timeout?: number }, context: ToolContext): Promise<ToolResult> {
    const { command, timeout = 30000 } = params;
    const { workspacePath, abortSignal } = context;

    // 路径验证（检测 cd 命令）
    if (this.detectPathEscape(command, workspacePath)) {
      return {
        success: false,
        error: 'Command attempts to escape workspace directory'
      };
    }

    // 执行命令（cwd = workspace）
    try {
      const result = await execWithAbort(command, {
        cwd: workspacePath,
        signal: abortSignal,
        timeout
      });

      return {
        success: true,
        stdout: result.stdout,
        stderr: result.stderr,
        exitCode: result.exitCode
      };
    } catch (error) {
      return {
        success: false,
        error: error.message
      };
    }
  }

  private detectPathEscape(command: string, workspacePath: string): boolean {
    // 简单检测：禁止 cd 到 workspace 外部
    const cdMatch = command.match(/cd\s+([^\s;|&]+)/);
    if (!cdMatch) return false;

    const targetPath = path.resolve(workspacePath, cdMatch[1]);
    return !targetPath.startsWith(workspacePath);
  }
}
```

**其他工具**:
- `ReadTool`: 读取文件内容（路径验证，限制 1MB）
- `WriteTool`: 写入文件（路径验证，创建目录）
- `EditTool`: 字符串替换编辑（基于 old_string/new_string）

#### 3. 文件监听服务

```typescript
class FileWatcherService {
  private watcher: FSWatcher | null = null;
  private debounceTimer: NodeJS.Timeout | null = null;

  watch(workspacePath: string, callback: () => void): void {
    // 停止旧的监听器
    this.stopWatch();

    // 启动新的监听器
    this.watcher = chokidar.watch(workspacePath, {
      ignored: /(^|[\/\\])\../,  // 忽略隐藏文件
      persistent: true,
      depth: 10  // 最多监听 10 层
    });

    this.watcher.on('all', (event, path) => {
      // 防抖：500ms 内只触发一次
      if (this.debounceTimer) clearTimeout(this.debounceTimer);

      this.debounceTimer = setTimeout(() => {
        callback();
      }, 500);
    });
  }

  stopWatch(): void {
    if (this.watcher) {
      this.watcher.close();
      this.watcher = null;
    }
  }
}
```

---

## 数据库设计

### Schema 设计

#### 完整 SQL Schema

```sql
-- Schema Version 管理表
CREATE TABLE IF NOT EXISTS schema_migrations (
  version INTEGER PRIMARY KEY,
  applied_at TEXT NOT NULL  -- ISO 8601 时间戳
);

-- Providers 表
CREATE TABLE IF NOT EXISTS providers (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  type TEXT NOT NULL DEFAULT 'openrouter',  -- v0.1 仅支持 openrouter
  base_url TEXT NOT NULL,
  api_key TEXT NOT NULL,  -- AES-256 加密存储
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

-- Models 表
CREATE TABLE IF NOT EXISTS models (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  provider_id INTEGER NOT NULL,
  name TEXT NOT NULL,  -- 模型名称（如 anthropic/claude-3.5-sonnet）
  temperature REAL NOT NULL DEFAULT 1.0,  -- 0-2
  max_tokens INTEGER NOT NULL DEFAULT 4096,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (provider_id) REFERENCES providers(id) ON DELETE CASCADE
);

-- Sessions 表
CREATE TABLE IF NOT EXISTS sessions (
  id TEXT PRIMARY KEY,  -- ULID
  title TEXT,  -- 自动生成（首条消息前 30 字符）
  workspace_path TEXT NOT NULL,
  current_model_id INTEGER NOT NULL,
  loop_id TEXT,  -- 当前活跃的 loop id
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL,
  FOREIGN KEY (current_model_id) REFERENCES models(id)
);

-- Messages 表
CREATE TABLE IF NOT EXISTS messages (
  id TEXT PRIMARY KEY,  -- ULID
  session_id TEXT NOT NULL,
  role TEXT NOT NULL,  -- 'user' | 'assistant'
  seq INTEGER NOT NULL,  -- 消息序号（从 0 开始）
  created_at TEXT NOT NULL,
  FOREIGN KEY (session_id) REFERENCES sessions(id) ON DELETE CASCADE
);

-- Message Parts 表（存储消息的每个部分）
CREATE TABLE IF NOT EXISTS message_parts (
  message_id TEXT NOT NULL,
  part_seq INTEGER NOT NULL,  -- 0-based
  part_type TEXT NOT NULL,  -- 'user_query' | 'thinking' | 'answer' | 'tool_use' | 'tool_result'
  content TEXT NOT NULL,  -- JSON 序列化
  created_at TEXT NOT NULL,
  PRIMARY KEY (message_id, part_seq),
  FOREIGN KEY (message_id) REFERENCES messages(id) ON DELETE CASCADE
);

-- 索引
CREATE INDEX IF NOT EXISTS idx_models_provider ON models(provider_id);
CREATE INDEX IF NOT EXISTS idx_sessions_updated ON sessions(updated_at DESC);
CREATE INDEX IF NOT EXISTS idx_messages_session ON messages(session_id, seq);
CREATE INDEX IF NOT EXISTS idx_message_parts_message ON message_parts(message_id, part_seq);
```

### 表关系

```
providers (1) ──────< (N) models
                        │
                        │ (current_model_id)
                        ↓
sessions (1) ──────< (N) messages (1) ──────< (N) message_parts
```

### 数据完整性

- **主键**: 所有表都有主键（ULID 或 AUTOINCREMENT）
- **外键**: 定义表关系，启用级联删除
- **唯一约束**: 无需额外唯一约束（v0.1）
- **非空约束**: 关键字段标记 NOT NULL
- **默认值**: temperature, max_tokens, type 等
- **索引**: 常查询字段（provider_id, session_id, updated_at）

### Migration 机制

**启动时自动检测并执行迁移**:

```typescript
class MigrationService {
  constructor(private db: Database) {}

  async migrate(): Promise<void> {
    // 创建 schema_migrations 表（如果不存在）
    this.db.exec(`
      CREATE TABLE IF NOT EXISTS schema_migrations (
        version INTEGER PRIMARY KEY,
        applied_at TEXT NOT NULL
      )
    `);

    // 获取当前版本
    const currentVersion = this.getCurrentVersion();

    // 获取所有待执行的迁移脚本
    const migrations = this.getMigrations();

    for (const migration of migrations) {
      if (migration.version > currentVersion) {
        this.logger.info(`Applying migration ${migration.version}`);

        try {
          this.db.exec(migration.sql);
          this.db.exec(`
            INSERT INTO schema_migrations (version, applied_at)
            VALUES (${migration.version}, '${new Date().toISOString()}')
          `);
          this.logger.info(`Migration ${migration.version} applied successfully`);
        } catch (error) {
          this.logger.error(`Migration ${migration.version} failed`, error);
          throw new Error(`Database migration failed at version ${migration.version}`);
        }
      }
    }
  }

  private getCurrentVersion(): number {
    const result = this.db.prepare(`
      SELECT MAX(version) as version FROM schema_migrations
    `).get();
    return result?.version ?? 0;
  }

  private getMigrations(): Array<{ version: number; sql: string }> {
    return [
      { version: 1, sql: fs.readFileSync('./migrations/001_initial.sql', 'utf-8') }
      // 未来版本继续添加
    ];
  }
}
```

**迁移文件示例 (001_initial.sql)**:

```sql
-- 001_initial.sql: 初始化数据库 schema
-- 内容即为上方完整 SQL Schema
```

---

## 流式消息处理架构

### 核心设计

**基于 Loop ID 的中断机制**:

1. **Loop 生命周期**:
   ```
   创建 Loop (生成 loopId) → 注册为 Session 活跃 Loop → 执行迭代 → 持久化（检查 loopId）
   ```

2. **中断流程**:
   ```
   用户点击中断 → 前端发送 IPC 事件 → 后端调用 loop.interrupt() →
   AbortController.abort() → LLM/工具停止 → finally 块持久化（检查 loopId）
   ```

3. **竞争处理**:
   ```
   Scenario: 用户中断 → 未等持久化完成 → 发送新消息

   旧 Loop:
     - 执行到 finally 块
     - 查询 session.loop_id (已更新为新 loopId)
     - loopId 不匹配 → 放弃持久化

   新 Loop:
     - 注册新 loopId 到 session
     - 正常执行和持久化
   ```

### 流式解析器

**将 LLM 的 SSE 流转换为结构化消息**:

```typescript
class StreamParser {
  private buffer = '';
  private currentPart: MessagePart | null = null;

  parse(chunk: string): MessagePart[] {
    this.buffer += chunk;
    const parts: MessagePart[] = [];

    // 解析 SSE 事件（格式：data: {...}\n\n）
    const events = this.buffer.split('\n\n');
    this.buffer = events.pop() || '';  // 保留不完整的事件

    for (const event of events) {
      if (!event.startsWith('data: ')) continue;

      try {
        const data = JSON.parse(event.slice(6));

        // 根据 data.type 判断消息类型
        if (data.type === 'thinking_delta') {
          if (!this.currentPart || this.currentPart.type !== 'thinking') {
            this.currentPart = { type: 'thinking', content: '' };
            parts.push(this.currentPart);
          }
          this.currentPart.content += data.delta;
        } else if (data.type === 'answer_delta') {
          if (!this.currentPart || this.currentPart.type !== 'answer') {
            this.currentPart = { type: 'answer', content: '' };
            parts.push(this.currentPart);
          }
          this.currentPart.content += data.delta;
        } else if (data.type === 'tool_use') {
          parts.push({
            type: 'tool_use',
            id: data.id,
            name: data.name,
            parameters: data.parameters
          });
        }
      } catch (error) {
        // 忽略解析错误
      }
    }

    return parts;
  }
}
```

### 消息 Upsert 逻辑

**内存中的消息构建**:

```typescript
class MessageBuilder {
  private parts: Map<number, MessagePart> = new Map();  // partSeq → part

  addOrUpdate(partSeq: number, part: MessagePart): void {
    const existing = this.parts.get(partSeq);

    if (existing && existing.type === part.type) {
      // 更新（流式追加）
      if (part.type === 'thinking' || part.type === 'answer') {
        existing.content += part.content;
      }
    } else {
      // 新增
      this.parts.set(partSeq, part);
    }
  }

  toArray(): MessagePart[] {
    return Array.from(this.parts.entries())
      .sort((a, b) => a[0] - b[0])
      .map(([_, part]) => part);
  }
}
```

---

## 工具系统设计

### 工具沙箱机制

**Bash 工具的沙箱策略**:

1. **cwd 限制**: 设置 `cwd = workspacePath`，命令默认在 workspace 内执行
2. **路径验证**: 检测 `cd` 命令，验证目标路径是否在 workspace 内
3. **超时控制**: 所有命令 30 秒超时
4. **中断支持**: 通过 `AbortSignal` 支持中断

**路径验证工具**:

```typescript
class PathValidator {
  static isWithinWorkspace(targetPath: string, workspacePath: string): boolean {
    const resolvedTarget = path.resolve(workspacePath, targetPath);
    const normalizedWorkspace = path.normalize(workspacePath);
    return resolvedTarget.startsWith(normalizedWorkspace);
  }

  static validateFileOperation(filePath: string, workspacePath: string): void {
    if (!this.isWithinWorkspace(filePath, workspacePath)) {
      throw new Error('File path is outside workspace boundary');
    }
  }
}
```

### 工具定义

**Read 工具**:
```typescript
{
  name: 'Read',
  description: 'Read file contents',
  inputSchema: {
    type: 'object',
    properties: {
      file_path: { type: 'string', description: 'Relative or absolute path to file' }
    },
    required: ['file_path']
  }
}
```

**Write 工具**:
```typescript
{
  name: 'Write',
  description: 'Write content to file (create or overwrite)',
  inputSchema: {
    type: 'object',
    properties: {
      file_path: { type: 'string' },
      content: { type: 'string' }
    },
    required: ['file_path', 'content']
  }
}
```

**Edit 工具**:
```typescript
{
  name: 'Edit',
  description: 'Edit file by replacing old_string with new_string',
  inputSchema: {
    type: 'object',
    properties: {
      file_path: { type: 'string' },
      old_string: { type: 'string' },
      new_string: { type: 'string' }
    },
    required: ['file_path', 'old_string', 'new_string']
  }
}
```

**Bash 工具**:
```typescript
{
  name: 'Bash',
  description: 'Execute bash command in workspace directory',
  inputSchema: {
    type: 'object',
    properties: {
      command: { type: 'string' },
      timeout: { type: 'number', default: 30000 }
    },
    required: ['command']
  }
}
```

---

## 中断机制实现

### 完整中断流程

**前端**:

```typescript
// 中断按钮点击事件
const handleInterrupt = async () => {
  // 1. 立即禁用按钮，显示"正在中断..."
  setButtonState('interrupting');

  // 2. 发送 IPC 事件
  await window.electron.invoke('message:interrupt', { sessionId });

  // 3. 按钮变为"发送"
  setButtonState('send');
};
```

**后端**:

```typescript
// IPC Handler
ipcMain.handle('message:interrupt', async (event, { sessionId }) => {
  const loop = activeLoops.get(sessionId);

  if (loop) {
    loop.interrupt();  // 调用 AbortController.abort()
    return { success: true };
  }

  return { success: false, error: 'No active loop' };
});
```

**Agent Loop**:

```typescript
class AgentLoop {
  interrupt(): void {
    this.abortController.abort();
    this.logger.info('Loop interrupted', { loopId: this.loopId });
  }

  async run(userQuery: string): Promise<void> {
    // ... 执行逻辑

    try {
      for (let iteration = 0; iteration < MAX_ITERATIONS; iteration++) {
        // 检查中断信号
        if (this.abortController.signal.aborted) {
          // 添加中断标记
          this.inMemoryMessages.push({
            type: 'answer',
            content: '[已中断]'
          });
          break;
        }

        // 调用 LLM（传递 signal）
        await this.callLLM(messages, { signal: this.abortController.signal });

        // 工具执行（传递 signal）
        await this.executeTools(toolCalls, { signal: this.abortController.signal });
      }
    } finally {
      // 持久化（检查 loop id）
      await this.flushMessages();
    }
  }
}
```

### Loop ID 竞争处理

**场景**: 用户中断 → 立即发送新消息

```typescript
// 新消息到达时
async function handleNewMessage(sessionId: string, userQuery: string) {
  // 1. 创建新 loop
  const newLoop = new AgentLoop(sessionId, ...);

  // 2. 注册新 loopId（会覆盖旧 loopId）
  await sessionService.updateLoopId(sessionId, newLoop.loopId);

  // 3. 启动新 loop
  await newLoop.run(userQuery);
}

// 旧 loop 的持久化逻辑
async function flushMessages() {
  const session = await sessionService.getById(this.sessionId);

  // 检查 loopId 是否匹配
  if (session.loopId !== this.loopId) {
    this.logger.warn('Loop ID mismatch, skip persistence');
    return;  // 放弃持久化
  }

  // 执行持久化
  await messageService.upsertMessages(this.sessionId, this.inMemoryMessages);
}
```

---

## 日志系统设计

### 日志架构

```
前端 (Renderer) → IPC → 主进程 (Main) → Pino Logger → 文件 (daily rotation)
后端 (Main)                             → Pino Logger → 文件 (daily rotation)
```

### Pino 配置

```typescript
// logger.ts
import pino from 'pino';
import { app } from 'electron';
import path from 'path';

const logDir = path.join(app.getPath('userData'), 'logs');
const isProduction = process.env.NODE_ENV === 'production';

export const logger = pino({
  level: isProduction ? 'info' : 'debug',
  transport: {
    targets: [
      // 控制台输出（开发模式）
      {
        target: 'pino-pretty',
        level: 'debug',
        options: { colorize: true }
      },
      // 文件输出（每日轮转）
      {
        target: 'pino/file',
        level: 'info',
        options: {
          destination: path.join(logDir, `backend-${new Date().toISOString().slice(0, 10)}.log`)
        }
      }
    ]
  }
});

// 前端日志通过 IPC 转发
ipcMain.on('log', (event, { level, message, data }) => {
  logger[level]({ process: 'renderer', ...data }, message);
});
```

### 日志内容

**后端日志**:
- HTTP/IPC 请求（请求 ID, 耗时）
- 数据库操作（SQL, 耗时）
- Agent Loop 状态（loopId, iteration, 中断）
- 工具调用（工具名, 参数, 结果, 耗时）
- 错误堆栈

**前端日志**:
- UI 交互事件（点击按钮, 切换 Session）
- IPC 调用（channel, 耗时）
- 错误捕获（React Error Boundary）

### 日志轮转

- **策略**: 每日轮转或文件大小超过 50MB
- **保留**: 最近 7 天
- **压缩**: 旧日志自动压缩为 .gz（v0.1 暂不实现）

---

## 持久化策略

### Iteration 级别 Flush

**设计原则**:
- 每个 iteration 结束时必定执行持久化（在 `finally` 块）
- 持久化采用 Upsert 逻辑（插入或更新）
- 持久化前检查 Loop ID 是否匹配

**Upsert 逻辑**:

```typescript
class MessageService {
  async upsertMessages(sessionId: string, parts: MessagePart[]): Promise<void> {
    // 1. 创建或获取 message
    let message = await this.getOrCreateMessage(sessionId, 'assistant');

    // 2. Upsert 每个 part
    for (let i = 0; i < parts.length; i++) {
      const part = parts[i];

      await this.db.prepare(`
        INSERT INTO message_parts (message_id, part_seq, part_type, content, created_at)
        VALUES (?, ?, ?, ?, ?)
        ON CONFLICT(message_id, part_seq) DO UPDATE SET
          content = excluded.content
      `).run(message.id, i, part.type, JSON.stringify(part), new Date().toISOString());
    }
  }
}
```

### 消息读取

**从数据库读取并重建消息结构**:

```typescript
async function loadMessages(sessionId: string): Promise<Message[]> {
  const rows = await db.prepare(`
    SELECT m.id, m.role, m.seq, p.part_seq, p.part_type, p.content
    FROM messages m
    JOIN message_parts p ON m.id = p.message_id
    WHERE m.session_id = ?
    ORDER BY m.seq, p.part_seq
  `).all(sessionId);

  // 重建消息结构
  const messages: Message[] = [];
  let currentMessage: Message | null = null;

  for (const row of rows) {
    if (!currentMessage || currentMessage.id !== row.id) {
      currentMessage = {
        id: row.id,
        role: row.role,
        parts: []
      };
      messages.push(currentMessage);
    }

    currentMessage.parts.push({
      type: row.part_type,
      content: JSON.parse(row.content)
    });
  }

  return messages;
}
```

---

## 安全设计

### API Key 加密

**使用 AES-256 对称加密**:

```typescript
import crypto from 'crypto';

class CryptoService {
  private algorithm = 'aes-256-cbc';
  private key = crypto.scryptSync(APP_SECRET, 'salt', 32);  // APP_SECRET 存储在环境变量

  encrypt(text: string): string {
    const iv = crypto.randomBytes(16);
    const cipher = crypto.createCipheriv(this.algorithm, this.key, iv);

    let encrypted = cipher.update(text, 'utf8', 'hex');
    encrypted += cipher.final('hex');

    return iv.toString('hex') + ':' + encrypted;
  }

  decrypt(encrypted: string): string {
    const [ivHex, encryptedText] = encrypted.split(':');
    const iv = Buffer.from(ivHex, 'hex');
    const decipher = crypto.createDecipheriv(this.algorithm, this.key, iv);

    let decrypted = decipher.update(encryptedText, 'hex', 'utf8');
    decrypted += decipher.final('utf8');

    return decrypted;
  }
}
```

### Workspace 安全

**所有文件操作前验证路径**:

```typescript
function validateWorkspacePath(targetPath: string, workspacePath: string): void {
  const resolved = path.resolve(workspacePath, targetPath);
  const normalized = path.normalize(workspacePath);

  if (!resolved.startsWith(normalized)) {
    throw new Error('Path is outside workspace boundary');
  }
}
```

### Bash 命令过滤

**v0.1 仅警告，不阻止**:

```typescript
const DANGEROUS_COMMANDS = ['rm -rf /', 'dd if=', 'mkfs', ':(){:|:&};:'];

function checkDangerousCommand(command: string): string | null {
  for (const dangerous of DANGEROUS_COMMANDS) {
    if (command.includes(dangerous)) {
      return `Warning: potentially dangerous command detected: ${dangerous}`;
    }
  }
  return null;
}
```

---

## 测试策略

### 前端测试

**单元测试** (Vitest):
- 工具函数测试（format, markdown）
- Zustand store 测试（状态更新逻辑）
- Hook 测试（useStreamMessage）

**组件测试** (Vitest + React Testing Library):
- 基础组件（CodeBlock, FileTree）
- 消息组件（ThinkingPart, AnswerPart）
- 表单组件（ProviderForm, ModelForm）

**E2E 测试** (Playwright):
- 完整流程：配置 Provider → 创建 Session → 发送消息 → 中断

### 后端测试

**单元测试** (Vitest):
- 工具执行逻辑（Read, Write, Edit, Bash）
- 路径验证（PathValidator）
- 流式解析器（StreamParser）

**集成测试** (Vitest):
- 数据库 CRUD（Repository 层）
- Agent Loop 执行流程
- IPC Handler

**数据库测试**:
- 使用内存数据库 `:memory:`
- 每个测试前执行 migration
- 每个测试后清空数据

---

## 开发计划建议

### 阶段 1: 基础设施（P0）

**任务**:
1. 项目初始化（Electron + React + TypeScript）
2. 数据库设置（SQLite + Migration）
3. IPC 框架搭建（contextBridge + 基础频道）
4. 日志系统实现（Pino + 日志轮转）
5. 基本 UI 框架（4 栏布局 + Ant Design）

**验收标准**:
- 应用启动成功，显示 4 栏布局
- 数据库自动创建并执行 migration
- IPC 通信正常（测试 echo 频道）
- 日志文件正常写入

### 阶段 2: 配置管理（P0）

**任务**:
1. Provider 配置功能（增删改查）
2. Model 配置功能（增删改查）
3. API Key 加密存储
4. 设置页面 UI

**验收标准**:
- 可添加 OpenRouter Provider（预填 base URL）
- 可添加模型并配置 temperature/max_tokens
- API Key 保存后无法查看
- 配置信息持久化到数据库

### 阶段 3: Session 管理（P0）

**任务**:
1. Session 创建（选择 workspace 和模型）
2. Session 列表展示和切换
3. Session 内切换模型
4. Session 数据持久化

**验收标准**:
- 可创建 Session 并绑定 workspace
- Session 列表可滚动和收起
- 切换 Session 时清空 Chat 区域
- Session 数据持久化到数据库

### 阶段 4: 基本对话（P0）

**任务**:
1. 用户消息发送和显示
2. LLM 调用（OpenRouter API）
3. Answer 消息流式渲染
4. 消息持久化

**验收标准**:
- 用户消息右对齐显示
- AI 回复流式渲染（逐字显示）
- 消息历史持久化并可恢复
- 错误时显示提示

### 阶段 5: 工具系统（P0）

**任务**:
1. 工具注册表实现
2. Read/Write/Bash 工具实现
3. 工具调用显示（Tool Use/Tool Result）
4. Workspace 路径验证

**验收标准**:
- AI 可调用 Read/Write/Bash 工具
- 工具调用显示清晰（折叠/展开）
- 所有操作限制在 workspace 内
- 工具错误有明确提示

### 阶段 6: 中断机制（P0）

**任务**:
1. 中断按钮 UI 和状态切换
2. AbortController 集成
3. Loop ID 竞争处理
4. 中断消息标记

**验收标准**:
- 点击中断后立即响应（< 50ms）
- LLM 和工具执行被中止
- 中断后已输出内容保留
- 新消息发送时旧 loop 放弃持久化

### 阶段 7: Thinking 和 Markdown（P1）

**任务**:
1. Thinking 消息渲染（自动折叠）
2. Answer Markdown 渲染（代码高亮）
3. Edit 工具实现
4. Files Tab 文件树展示

**验收标准**:
- Thinking 处理中展开，完成后折叠
- Markdown 渲染准确（表格、代码块）
- 代码块有复制按钮
- Files Tab 显示文件树并支持展开

### 阶段 8: 优化和测试（P1）

**任务**:
1. 文件树自动刷新（chokidar）
2. 单元测试覆盖（核心逻辑）
3. E2E 测试（完整流程）
4. 性能优化（消息渲染、数据库查询）

**验收标准**:
- AI 修改文件后 Files Tab 自动刷新
- 单元测试覆盖率 > 70%
- E2E 测试通过（Provider 配置 → 对话 → 中断）
- 应用启动时间 < 3 秒

---

## 技术决策记录

### 为什么选择 Electron 而不是 Tauri？

**原因**:
1. **生态成熟**: Electron 生态更成熟，Ant Design 兼容性更好
2. **开发效率**: v0.1 优先快速迭代，Electron 文档丰富，调试工具完善
3. **性能妥协**: v0.1 对包体积和启动速度要求不高，可接受 Electron 的开销
4. **未来迁移**: 架构分层清晰，后续可迁移到 Tauri

### 为什么选择 IPC 而不是 HTTP？

**原因**:
1. **简化部署**: 内嵌后端无需管理端口，避免端口冲突
2. **低延迟**: IPC 通信延迟更低（无网络栈开销）
3. **安全性**: 无需考虑 CORS、CSRF 等 Web 安全问题
4. **适合桌面**: v0.1 仅桌面应用，无远程访问需求

### 为什么选择 Zustand 而不是 Redux？

**原因**:
1. **代码量少**: Zustand API 简洁，减少样板代码
2. **学习曲线低**: v0.1 状态复杂度适中，无需 Redux 的严格模式
3. **性能良好**: Zustand 性能优异，支持细粒度订阅
4. **TypeScript 友好**: 类型推断完善

### 为什么选择 better-sqlite3 而不是 Prisma？

**原因**:
1. **轻量级**: better-sqlite3 无额外依赖，适合桌面应用
2. **同步 API**: 同步 API 更适合 Electron 主进程，简化逻辑
3. **完全控制**: 直接写 SQL，无 ORM 抽象层开销
4. **性能**: better-sqlite3 性能优于异步库（单用户场景）

---

## 风险与挑战

### 技术风险

**风险**: Electron 应用体积大（~150MB）
**规避措施**: v0.1 接受此开销，v1.0 考虑迁移 Tauri

**风险**: 流式消息渲染性能问题（大量 DOM 更新）
**解决方案**: 使用虚拟滚动（react-window）优化长消息列表

**风险**: SQLite 并发写入限制
**解决方案**: v0.1 单用户场景无问题，v1.0 考虑读写分离

### 安全风险

**风险**: Bash 工具执行任意命令
**防护措施**: 限制 workspace 范围，警告危险命令，未来版本增加沙箱

**风险**: API Key 存储安全性
**防护措施**: AES-256 加密，密钥存储在应用目录（v0.1 可接受）

### 用户体验风险

**风险**: 中断响应延迟（LLM API 可能不支持立即中断）
**解决方案**: 前端立即响应，后端尽力中止，超时强制结束

**风险**: 文件树加载慢（大型项目）
**解决方案**: 分页加载，默认展示 1 级，按需加载子级

---

## 附录

### 依赖版本锁定

```json
{
  "dependencies": {
    "electron": "^28.0.0",
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "antd": "^5.12.0",
    "zustand": "^4.4.0",
    "react-markdown": "^9.0.0",
    "rehype-highlight": "^7.0.0",
    "highlight.js": "^11.9.0",
    "better-sqlite3": "^9.2.0",
    "openai": "^4.20.0",
    "pino": "^8.17.0",
    "chokidar": "^3.5.0",
    "crypto-js": "^4.2.0",
    "ulid": "^2.3.0",
    "date-fns": "^3.0.0",
    "zod": "^3.22.0"
  },
  "devDependencies": {
    "typescript": "^5.3.0",
    "vite": "^5.0.0",
    "@vitejs/plugin-react": "^4.2.0",
    "vitest": "^1.1.0",
    "playwright": "^1.40.0",
    "eslint": "^8.56.0",
    "prettier": "^3.1.0"
  }
}
```

### 文件路径约定

- **用户数据目录**: `{用户目录}/.oobt_team/`
- **数据库文件**: `{用户数据目录}/data.db`
- **日志目录**: `{用户数据目录}/logs/`
- **前端日志**: `logs/frontend-YYYY-MM-DD.log`
- **后端日志**: `logs/backend-YYYY-MM-DD.log`

### 环境变量

```bash
# 开发环境
NODE_ENV=development
LOG_LEVEL=debug
APP_SECRET=your-secret-key-for-encryption

# 生产环境
NODE_ENV=production
LOG_LEVEL=info
APP_SECRET=production-secret-key
```

---

**文档状态**: 待确认
**创建时间**: 2026-02-17
**创建者**: Architect Agent
**对应 PRD**: Version 1.0
