---
name: agent-dev
description: OOBT_TEAM 项目的 Agent 领域开发约定。设计或实现 agent 系统、多 agent 协作、消息持久化、session 管理时自动加载。
user-invocable: false
---

# Agent 开发约定

本项目（OOBT_TEAM）在 Agent 领域的核心开发约定。所有 agent 相关设计和实现必须遵循以下规范。

## 多 Agent 协作模式

项目认可四种协作模式，按需选用或融合，目标是超越任何单一模式：

### 1. 前台模式
- 不同 agent 轮流接待用户，共享上下文
- 每个 agent 需自行判断退出时机并唤起其他 agent

### 2. Agent as Tool
- agent 封装为工具供调用，本质仍是工具
- 调用方无需关心内部实现

### 3. SubAgents（子 agent）
- 主 agent 创建子 agent 执行任务，子 agent 具备完整的智能性和泛用性
- 类比 Java 线程池 `executeAll`
- **客户端场景**（资源不稀缺）：可在 loop 中 wait 等待子 agent 返回
- **通用场景**：发起所有子 agent 后退出 loop，记录状态，等待唤起
- **多子 agent 并发结果处理**（二选一）：
  - 每个子 agent 返回后立即请求 LLM，同时汇报所有任务进展
  - 等待所有子 agent 完成后统一唤起并汇报

### 4. Swarm/Team 模式
- agents 之间可相互感知和通讯
- 设计三要素：
  1. **通信方式和协议**：消息格式和内容协议
  2. **通信时机和条件**：何时触发通信
  3. **信息处理逻辑**：各 agent 如何处理收到的消息

## Agent Loop 中断处理

| 类型 | 说明 | 性质 |
|------|------|------|
| 超过迭代次数 | 正常结束 | 非 interruption |
| 等待用户返回 | 如 write 需交互 | 可 interrupt 或 wait |
| 用户主动中断 | 用户点击终端 | interruption |

## 工具系统

采用 Claude `tool_use` 协议。

## 消息持久化

### 存储结构
- 每轮交互保存 2 个 message（user + assistant）
- content 为数组，每个 item 为一个 **part**
- 严格按顺序保存，ID = message id（ULID）+ part seq（0-based）

### Part 类型

**user parts**: user query / tool result（每个工具一个 item）/ system reminder

**assistant parts**: thinking / answer / tool_use（每个工具调用一个 item）

### LLM Message 转译（prompt caching）
1. 与实际发送/收到的逻辑消息保持一致
2. cache control 等在 provider/protocol 层添加，不在消息层处理
3. 动态 system reminder 必须保存（否则隐式缓存失效）
4. ID 体系与持久化消息一致

### UI Component 转译
- 一个 part 可触发多个 UI component
- ID 格式：`{message_id}.{part_seq}.{ui_component_seq}`
- 前端 **upsert 逻辑**：不存在则渲染，存在则更新（支持流式）

### 存储读写模式
```
for each iteration {
    try {
        // 每次从 DB 重新读取构建（保证一致性）
        // 执行逻辑，内存中记录变化（持续 upsert）
        // 工具调用构建消息供下次 iteration 发送
    } catch { /* 错误处理 */ }
    finally {
        // 必定持久化（flush 内存中变化的 message）
    }
}
```

## Session 设计

- 每个新对话对应一个 session
- 子 agent 单独起 session，不与父 agent 共享上下文
- 子 agent 记录 `parentSessionId` 作为关联

## 用户点击中断

1. **立即响应**：中断按钮单独的事件响应，立刻设置标志位，按钮立刻变为发送按钮
2. **Loop 尽快结束**：标志位为 true 后，当前 loop 应尽快结束并回收资源；内存中的消息无法再更新，但 iteration 结束时仍需持久化
3. **竞争处理**：用户中断后未等持久化完成就发起新对话时，依赖 **loop id** 机制 —— 每个 agent loop 有唯一 id 保存在 session 中，loop 持久化时判断自身是否仍为该 session 的活跃 loop id，若不是则放弃持久化

## 可追溯性

1. **日志全面**：frontend、backend 都需完整日志，便于排查问题（尤其是 AI 排查）
2. **支持接入 langfuse**
