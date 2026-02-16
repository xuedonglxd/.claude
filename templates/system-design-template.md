# 系统设计文档

## 项目信息

**项目名称**: [项目名称]
**设计版本**: 1.0
**设计日期**: [YYYY-MM-DD]
**PRD 版本**: [对应的 PRD 版本号]

---

## 技术架构概览

### 架构图（文本描述）

```
┌─────────────────────────────────────────┐
│           Frontend ([Framework])        │
│  ┌─────────────┐     ┌─────────────┐   │
│  │  [Framework] │     │   Router    │   │
│  │  Components  │ ←─→ │   State     │   │
│  └─────────────┘     └─────────────┘   │
└─────────────┬───────────────────────────┘
              │ HTTP/WebSocket
              ↓
┌─────────────────────────────────────────┐
│          Backend ([Runtime])            │
│  ┌─────────────┐     ┌─────────────┐   │
│  │  [Framework] │ ←─→ │ Controllers │   │
│  │   Routes     │     │   Services  │   │
│  └─────────────┘     └──────┬──────┘   │
└─────────────────────────────┼───────────┘
                              ↓
              ┌───────────────────────────┐
              │   Database ([Database])   │
              │    [tables...]            │
              └───────────────────────────┘
```

### 技术栈

#### 前端技术栈
- **框架**: [React / Vue / Svelte / 其他]
- **语言**: [TypeScript / JavaScript]
- **构建工具**: [Vite / Next.js / Nuxt / 其他]
- **状态管理**: [Context / Zustand / Redux / Pinia / 其他]
- **路由**: [React Router / Next.js Router / Vue Router / 其他]
- **UI 组件库**: [shadcn/ui / Ant Design / Material-UI / 自定义]
- **样式**: [Tailwind CSS / CSS Modules / Styled Components]
- **HTTP 客户端**: [Axios / Fetch API]
- **表单处理**: [React Hook Form / Formik / 原生]
- **其他库**:
  - [库名]: [用途]

#### 后端技术栈
- **运行时**: [Node.js / Python / Go / Rust / 其他]
- **框架**: [Express / Fastify / FastAPI / Gin / Actix / 其他]
- **语言**: [TypeScript / Python / Go / Rust]
- **认证**: [JWT / Session / OAuth2]
- **密码加密**: [bcrypt / argon2]
- **数据验证**: [Zod / Joi / Pydantic / 其他]
- **ORM/数据库客户端**: [Prisma / TypeORM / SQLAlchemy / GORM / 其他]
- **其他中间件**:
  - [中间件名]: [用途]

#### 数据库
- **类型**: [PostgreSQL / MySQL / SQLite / MongoDB]
- **选择原因**: [说明为什么选择这个数据库]

#### 开发工具
- **包管理**: [npm / pnpm / yarn / pip / cargo]
- **代码规范**: [ESLint + Prettier / Ruff / golangci-lint]
- **测试框架**: [Jest / Vitest / Playwright / pytest]
- **版本控制**: Git

---

## 前端架构设计

### 目录结构

```
frontend/
├── src/
│   ├── components/          # 可复用组件
│   │   ├── ui/             # 基础 UI 组件
│   │   ├── layout/         # 布局组件
│   │   └── features/       # 功能组件
│   ├── pages/              # 页面组件
│   ├── hooks/              # 自定义 Hooks / Composables
│   ├── contexts/           # 全局状态
│   ├── services/           # API 调用
│   ├── types/              # 类型定义
│   ├── utils/              # 工具函数
│   └── constants/          # 常量定义
├── public/                 # 静态资源
└── package.json
```

### 核心模块

#### 1. 路由设计

**路由表**（基于 PRD 的页面设计）:

| 路径 | 页面 | 权限 | 说明 |
|------|------|------|------|
| `/` | Home | Public | 首页 |
| `/login` | Login | Public | 登录页 |
| `/register` | Register | Public | 注册页 |
| `/dashboard` | Dashboard | Private | 用户仪表盘 |
| ... | ... | ... | ... |

**路由守卫**:
- Public routes: 无需认证
- Private routes: 需要认证，未登录跳转到 /login
- Admin routes: 需要管理员权限

#### 2. 状态管理设计

**全局状态**:
- `authState`: 用户认证状态（token, user info）
- `themeState`: 主题设置（dark/light）
- `[其他全局状态]`

**本地状态**:
- 组件内部状态
- 表单状态

#### 3. API 通信层

```
// API 客户端配置
// - baseURL: '/api'
// - 请求拦截器（添加 token）
// - 响应拦截器（统一错误处理）
// - 各模块的 API 方法
```

#### 4. 组件设计原则

- **UI 组件**: 无状态，纯展示
- **容器组件**: 有状态，处理逻辑
- **页面组件**: 组合多个组件，处理路由
- **自定义 Hooks**: 复用逻辑

---

## 后端架构设计

### 目录结构

```
backend/
├── src/
│   ├── routes/             # 路由定义
│   ├── controllers/        # 控制器（处理请求）
│   ├── services/           # 业务逻辑层
│   ├── models/             # 数据模型
│   ├── middleware/         # 中间件
│   ├── db/                 # 数据库相关
│   │   ├── connection
│   │   └── migrations/
│   ├── utils/              # 工具函数
│   ├── types/              # 类型定义
│   ├── config/             # 配置
│   └── server              # 服务器入口
├── tests/                  # 测试
└── package.json
```

### 分层架构

```
Routes (路由层)
    ↓ 接收请求，参数验证
Controllers (控制器层)
    ↓ 处理请求，调用服务
Services (业务逻辑层)
    ↓ 执行业务逻辑
Models/Database (数据层)
    ↓ 数据持久化
```

### API 设计

**RESTful API 端点**（基于 PRD 功能模块）:

#### 认证模块
- `POST /api/auth/register` - 用户注册
- `POST /api/auth/login` - 用户登录
- `POST /api/auth/logout` - 用户登出
- `POST /api/auth/refresh` - 刷新 token

#### [功能模块]
- `GET /api/[resource]` - 获取列表
- `GET /api/[resource]/:id` - 获取详情
- `POST /api/[resource]` - 创建
- `PUT /api/[resource]/:id` - 更新
- `DELETE /api/[resource]/:id` - 删除

**统一响应格式**:

```
{
  success: boolean,
  data?: T,
  error?: { code: string, message: string },
  pagination?: { page, pageSize, total, totalPages }
}
```

**错误码**:
- 400: 请求参数错误
- 401: 未认证
- 403: 权限不足
- 404: 资源不存在
- 409: 资源冲突
- 500: 服务器错误

### 中间件设计

1. **认证中间件** - 验证 token，注入用户信息
2. **权限中间件** - 检查角色和操作权限
3. **验证中间件** - 数据验证
4. **错误处理中间件** - 统一错误格式和日志

---

## 数据库设计

### Schema 设计

**基于 PRD 的数据需求设计表结构**

#### 表1: users（用户表）

```sql
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  email VARCHAR(255) UNIQUE NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  name VARCHAR(100) NOT NULL,
  status VARCHAR(20) DEFAULT 'active',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

#### 表2: [根据 PRD 设计]

```sql
CREATE TABLE [table_name] (
  -- 字段定义
  -- 索引
  -- 外键约束
);
```

### 表关系

```
users (1) ──────< (N) [相关表]
```

### 数据完整性

- **主键**: 每个表都有主键
- **外键**: 定义表之间的关系
- **唯一约束**: 如 email
- **非空约束**: 关键字段
- **默认值**: 时间戳、状态等
- **索引**: 常查询的字段

---

## 认证与授权

### 认证流程

```
1. 用户登录 → 服务器验证凭证
2. 验证成功 → 生成 JWT token (access + refresh)
3. 返回 token 给前端
4. 前端存储 token
5. 后续请求在 Authorization header 中携带 token
6. 服务器验证 token → 允许/拒绝请求
```

### 权限控制

- **角色**: admin, user, guest
- **权限矩阵**:

| 资源 | 创建 | 读取 | 更新 | 删除 |
|------|------|------|------|------|
| 自己的资源 | user | user | user | user |
| 他人资源 | - | public | - | - |
| 全部资源 | admin | admin | admin | admin |

---

## 安全设计

- **密码安全**: bcrypt/argon2 哈希，永不存储明文
- **API 安全**: CORS、Rate limiting、输入验证
- **XSS 防护**: 转义用户输入、CSP headers
- **CSRF 防护**: SameSite cookie

---

## 测试策略

### 前端测试
- **单元测试**: 工具函数、Hooks
- **组件测试**: 组件渲染和交互
- **E2E 测试**: 关键用户流程（Playwright）

### 后端测试
- **单元测试**: 服务层、工具函数
- **集成测试**: API 端点
- **数据库测试**: 使用测试数据库

---

## 开发计划建议

### 阶段 1: 基础设施（P0）
- 项目初始化、数据库设置、认证系统、基本 UI 框架

### 阶段 2: 核心功能（P0）
- [PRD 中的 P0 功能]

### 阶段 3: 次要功能（P1）
- [PRD 中的 P1 功能]

### 阶段 4: 优化和扩展（P2）
- [PRD 中的 P2 功能]、性能优化

---

## 技术决策记录

### 为什么选择 [技术A] 而不是 [技术B]？
- [原因]

---

## 风险与挑战

- **技术风险**: [风险]: [规避措施]
- **性能风险**: [风险]: [解决方案]
- **安全风险**: [风险]: [防护措施]

---

**文档状态**: 待确认
**创建时间**: [YYYY-MM-DD]
**创建者**: Architect Agent
**对应 PRD**: Version [N].0
