# Architecture Snapshot: Before Desktop Expansion

**Project:** YL-Private-Agents (fork of Sanuu7/AndroidHarness Release 4.0)  
**Branch:** `feat/kotlin-desktop-expansion-v2`  
**Base:** `rebrand/yl-private-agents` (c2f12baf + 4 rebrand commits)  
**Date:** 2026-12-02  
**Status:** Documenting current state before Phase 1 porting

---

## 📊 Project Overview

YL-Private-Agents is an Android-only AI agent application. The goal of this expansion is to add a native Desktop (Windows/Linux/macOS) CLI/TUI that shares the same agent brain via a shared Kotlin JVM module (`:engine-core`).

### Current State (Android Only)
```
YL-Private-Agents/
└─ app/                 ← Android app (Kotlin + Compose)
   ├─ agent/            ← AgentEngine.kt (2,863 lines) + 44 helper files
   ├─ tools/            ← 69 tool files
   ├─ llm/              ← 36 LLM provider files
   ├─ data/db/          ← Room ORM (schema v27)
   ├─ data/env/         ← Linux environment (Termux, Shizuku)
   ├─ ui/               ← Compose UI (~200 files)
   └─ (other modules)
```

---

## 📦 Module Structure

### Single Module: `:app`
**Type:** Android application  
**Package:** `com.ylprivate.agents`  
**Namespace:** `com.ylprivate.agents`  
**Application ID:** `com.ylprivate.agents`

```
app/
├─ build.gradle.kts          ← Android plugin, Compose, Room, OkHttp, etc.
├─ src/main/
│  ├─ AndroidManifest.xml
│  ├─ java/com/ylprivate/agents/
│  │  ├─ agent/              (45 files) — AgentEngine, RunManager, etc.
│  │  ├─ tools/              (69 files) — ToolRegistry, ReadFileTool, BashTool, etc.
│  │  ├─ llm/                (36 files) — ProviderRegistry, OpenAI, Anthropic, Gemini
│  │  ├─ data/db/            (2 files) — Database.kt (Room), ChatSearch.kt
│  │  ├─ data/env/           ← LinuxEnvironmentManager, ShizukuManager (Termux)
│  │  ├─ ui/                 (~200 files) — Compose UI
│  │  └─ ...other modules
│  └─ res/
│     ├─ values/strings.xml   ← app_name = "YL Private Agents"
│     ├── values/themes.xml   ← Theme.YLPrivateAgents
│     └── mipmap-*/ic_launcher*
└─ src/test/                 ← Unit tests
```

---

## 🧠 Key Source Files

### Agent Core (`agent/`)

| File | Lines | Purpose |
|------|-------|---------|
| `AgentEngine.kt` | 2,863 | Main agent loop — streams model, executes tools, handles permissions |
| `RunManager.kt` | ~1,789 | Session orchestration — start/resume/stop runs |
| `ApprovalRequest.kt` | ~100 | Tool approval flow (confirm-all, confirm-risky, full-auto) |
| `QuestionRequest.kt` | ~100 | User question flow (multi-select options) |
| `EnvironmentRequest.kt` | ~100 | Linux environment setup requests |
| `SideQuestions.kt` | ~183 | Side question handling |
| `AutoCompaction.kt` | ~27 | Context auto-compaction |
| `ContextHygiene.kt` | ~137 | Context window management |
| `HistoryCompactor.kt` | ~125 | Conversation compaction |
| `StreamRetrier.kt` | ~274 | Stream retry with backoff |

### Tools (`tools/`)

| Category | Count | Examples |
|----------|-------|----------|
| File operations | ~10 | ReadFileTool, WriteFileTool, EditFileTool, SearchFilesTool |
| Shell | ~5 | BashTool, ShellTool, ShellPolicy |
| Git | ~5 | GitCommandTool, GitHubTools |
| Web | ~5 | WebFetchTool, WebSearchTool |
| MCP client | ~8 | McpManager, McpConnection, McpTransport |
| Android-specific | ~15 | PhoneControlTool, ReminderTool, ContactsTool, Shizuku tools |
| Chat/Memory | ~10 | MemoryTools, ChatAgentTools, SideQuestion tools |

### LLM Providers (`llm/`)

| File | Purpose |
|------|---------|
| `Llm.kt` | Provider interface, ProviderConfig, RequestOptions, ToolSchema |
| `OpenAiCompatProvider.kt` | OpenAI-compatible API |
| `AnthropicProvider.kt` | Anthropic Claude API |
| `GoogleProvider.kt` | Gemini API |
| `ModelsDev.kt` | Local model discovery |
| + 30 more | Provider tests, streaming, caching, etc. |

### Database (`data/db/`)

| File | Lines | Purpose |
|------|-------|---------|
| `Database.kt` | ~200 | RoomDatabase with SessionEntity, MessageEntity, etc. |
| `ChatSearch.kt` | ~50 | FTS4 search over messages |

**Entities:**
- `SessionEntity` — id, title, createdAt, updatedAt, token counts, projectId, compactionSummary, pendingPlan, modelSelectionJson, workspaceSelectionJson, conversationJson, workProjectId
- `MessageEntity` — id, sessionId, role, text, toolCallsJson, toolCallId, ...

**Schema Version:** Room v27

### Platform-Specific (`data/env/`)

| Class | Purpose |
|-------|---------|
| `LinuxEnvironmentManager` | Termux-based Linux environment (Android only) |
| `ShizukuManager` | Shizuku ADB permission (Android only) |
| `DeviceAccessManager` | Device access control (Android only) |

---

## 🔧 Dependencies

**Key libraries (from `app/build.gradle.kts`):**

| Library | Version | Purpose |
|---------|---------|---------|
| Kotlin | 2.0.0 | Language |
| Jetpack Compose | 1.7.3 | Android UI |
| Room | 2.6.1 | SQLite ORM |
| OkHttp | 4.12.0 | HTTP client |
| kotlinx-coroutines | 1.9.0 | Async |
| kotlinx-serialization | 1.7.3 | JSON serialization |

**Android-only dependencies (NOT portable to `:engine-core`):**
- `androidx.room:*` — Room ORM (Android only)
- `androidx.compose:*` — Compose UI (Android only)
- `android.*` — Android SDK classes
- Termux/Shizuku — Android environment managers

---

## 🔄 Data Flow

```
User Input (Compose UI)
    ↓
AgentEngine.run(sessionId, turnId, config, apiKey)
    ↓
  1. Build model request (system prompt + conversation history)
  2. Stream model response (StreamEvent)
  3. Parse tool calls from model
  4. Execute tools (ToolRegistry.execute())
  5. Feed results back to model
  6. Repeat until model stops (Finished event)
    ↓
  Save to Room (SessionEntity, MessageEntity)
    ↓
  UI updates (Compose recomposition)
```

---

## 🎯 What Needs to Port to `:engine-core`

### Portable (Pure Kotlin JVM) ✅
- `AgentEngine` core logic (agent loop, streaming, tool dispatch)
- `ToolRegistry` + `Tool` interface
- LLM providers (OpenAI, Anthropic, Gemini via OkHttp)
- `ProviderConfig`, `RequestOptions`, `ToolSchema`
- Data models (SessionRecord, MessageRecord — canonical shapes)
- CRDTs + Vector Clocks (NEW — for sync)

### Platform-Specific ❌ (Stay in `:app` or `:desktop-jvm`)
- Room ORM → Replace with JDBC SQLite (desktop) / Room (Android)
- Compose UI → Replace with Lanterna TUI (desktop)
- Android Keystore → Replace with Windows Credential Manager / Linux Secret Service
- Termux/Shizuku → Not needed on desktop (native shell)
- Android-specific tools (PhoneControl, Reminder, Contacts) → Android only

### New (Sync Layer) ✅
- `CrdtEngine` — CRDT merge logic
- `VectorClock` — Per-device logical clock
- `WebSocketSync` — Real-time sync (Ktor)
- `FileSync` — Offline sync (JSONL)

---

## 📋 References

- Implementation Plan: `docs/desktop-expansion-plan/IMPLEMENTATION_PLAN.md`
- Architecture: `docs/desktop-expansion-plan/SMART_SYNC_ARCHITECTURE.md`
- Plan Overview: `docs/desktop-expansion-plan/README.md`
- AI Memory: `.memory/STATUS.md`, `.memory/PROGRESS.md`, `.memory/DECISIONS.md`, `.memory/BLOCKERS.md`

---

**Next:** Phase 1 Task 1.1 — Create `:engine-core` module
