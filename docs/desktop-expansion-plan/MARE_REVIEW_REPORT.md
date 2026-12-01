# Mare Code Review & Analysis Report
**Date:** 2026-12-02  
**Reviewer:** OpenCode AI Assistant  
**Purpose:** Evaluate mare as a fork base for YL-Private-Agents desktop CLI

---

## Executive Summary

✅ **RECOMMENDATION: Mare is an EXCELLENT choice for fork**

**Key Strengths:**
- ✅ Complete ACP implementation (`mare acp` command)
- ✅ Lua 5.5 plugin system (hot-reloadable, extensible)
- ✅ Rust safety boundary (OS sandboxing, project trust)
- ✅ Cross-platform (Windows, Linux, macOS)
- ✅ Multiple frontends (TUI, RPC, ACP, Web, Headless JSON)
- ✅ Apache 2.0 license (permissive for fork)
- ✅ Well-documented (signalridge.github.io/mare)

**Concerns:**
- ⚠️ Requires Rust 1.100.0 (latest stable, not released yet — bleeding edge)
- ⚠️ Large dependency tree (mlua, tokio, agent-client-protocol, ratatui, etc.)
- ⚠️ Lua scripting layer adds complexity

---

## Architecture Review

### Core Structure (Workspace Crates)

```
mare/
├── crates/
│   ├── mare-cli/          ← Binary entry point (bin/mare.rs)
│   ├── mare-kernel/       ← Plugin kernel (ctx, services, events, lifecycle)
│   ├── mare-plugin/       ← Lua runtime + built-in plugin preset
│   ├── mare-host/         ← Kernel + plugins + frontends; session orchestrator
│   ├── mare-binding/      ← Rust ↔ Lua bindings (tools, process, fs)
│   ├── mare-protocol/     ← RPC protocol 3.1 (JSON-RPC 2.0 over JSONL)
│   ├── mare-tui/          ← Terminal UI (ratatui)
│   ├── mare-config/       ← Config loading (init.lua, .mare/init.lua)
│   ├── mare-store/        ← Session persistence (JSONL)
│   ├── mare-edit/         ← File editing (apply_patch, replace)
│   ├── mare-shared/       ← Shared utilities
│   └── mare-plugin-manager/ ← Git package management
```

### Plugin System (Lua 5.5)

**Built-in Plugins** (56 plugins in `crates/mare-plugin/preset/plugins/`):
- `agent.lua` — Agent loop (turns, steps, tool execution)
- `tools.lua` — Tool registry (read_file, write_file, edit_file, bash, etc.)
- `provider-openai.lua`, `provider-anthropic.lua`, `provider-google.lua` — LLM providers
- `permissions.lua` — Permission policy (confirm-all, confirm-risky, full-auto, full-access)
- `compact.lua` — Context compaction
- `subagent.lua` — Subagent support
- `mcp.lua` — MCP client
- `session.lua` — Session persistence
- `commands.lua` — Slash commands (`/reload`, `/rewind`, etc.)
- `statusline.lua`, `theme-default.lua` — UI components

**Hot Reload:** `/reload` rebuilds plugins without losing session

**Configuration:** `~/.config/mare/init.lua` + `.mare/init.lua` (project-local)

### ACP Implementation (`mare acp`)

**Location:** `crates/mare-cli/src/acp/`
- `mod.rs` — ACP server over stdio (agent-client-protocol crate)
- `wire.rs` — Outbound serialization (secret redaction)
- `turns.rs` — Per-session and per-turn plumbing
- `approvals.rs` — Permission approval flow
- `helpers.rs` — Session resolution, command extraction

**Supported ACP Methods:**
| Method | Type | Implemented |
|--------|------|-------------|
| `initialize` | request | ✅ |
| `authenticate` | request | ✅ (no-op) |
| `session/new` | request | ✅ |
| `session/load` | request | ✅ (replay history) |
| `session/resume` | request | ✅ |
| `session/list` | request | ✅ |
| `session/close` | request | ✅ |
| `session/set_config_option` | request | ✅ |
| `session/prompt` | request | ✅ |
| `session/cancel` | notification | ✅ |
| `session/request_permission` | server request | ✅ |
| `session/update` | notification | ✅ (streaming) |

**Protocol Version:** Agent Client Protocol v1 (via `agent-client-protocol` crate v5.6.1)

**Usage:**
```json
{
  "command": "mare",
  "args": ["acp"]
}
```

**Options:** `-m`, `--model`, `--agent`, `-e`, `--effort`, `--tools`, `--exclude-tools`, `--append-system-prompt`, `--name`, `--set`, `--trust`, `--no-trust`, `--approve-mcps`, `--clean`, `-C`, `--cwd`

---

## Key Dependencies

### Rust Crates (from Cargo.toml)

| Crate | Version | Purpose |
|-------|---------|---------|
| `mlua` | workspace | Lua 5.5 VM binding |
| `agent-client-protocol` | workspace | ACP implementation |
| `tokio` | workspace | Async runtime |
| `ratatui` | workspace (via mare-tui) | Terminal UI |
| `anyhow` | workspace | Error handling |
| `serde` / `serde_json` | workspace | Serialization |
| `clap` | workspace | CLI argument parsing |
| `tracing` | workspace | Logging |
| `uuid` | workspace | Session IDs |
| `sha2` | workspace | Hashing |
| `mimalloc` | workspace | Custom allocator |

**Rust Toolchain:** 1.100.0 (not released yet, bleeding edge)

### Build Characteristics

**Optimization:**
- Dev: `opt-level = "line-tables-only"` (fast incremental)
- Release: `opt-level = "s"` (size), hot paths at `opt-level = 3`
- LTO: `true` (release)
- Panic: `unwind` (mlua needs it for plugin isolation)
- Strip: `debuginfo` (keep symbols for crash reports)

**Hot-path crates optimized even in dev:**
- `mlua-sys`, `mlua` (Lua VM)
- `pulldown-cmark` (Markdown)
- `syntect`, `fancy-regex`, `regex-automata`, `regex-syntax` (syntax highlighting)
- `serde_json` (JSON)
- `unicode-segmentation` (text)
- `mare-tui` (UI)

---

## Safety & Security

### OS Sandboxing (Rust)
- **Linux:** bubblewrap or Landlock
- **macOS:** Seatbelt
- **Windows:** Restricted tokens + optional enhanced tier

### Project Trust
- `trust.json` or `MARE_TRUST_DEFAULT` env var
- `--trust` / `--no-trust` flags
- ACP never prompts interactively (uses saved decision or flag)

### Pre-Edit File Snapshots
- `/rewind` command restores files

### Crash-Safe Sessions
- JSONL format (each line is a valid JSON object)

### Lua Watchdog
- Plugins run in isolated Lua VMs
- Panics in Rust callbacks → Lua errors (no process crash)

---

## Comparison vs. Android `:app` Agent

| Aspect | Android `:app` | mare (Rust + Lua) |
|--------|---------------|-------------------|
| **Language** | Kotlin JVM | Rust core + Lua plugins |
| **Agent loop** | AgentEngine.kt (2,863 lines) | agent.lua + Lua submodules |
| **Tools** | 62 Kotlin files (~15k lines) | tools.lua + Lua submodules |
| **LLM providers** | 26 Kotlin files (~8k lines) | provider-*.lua plugins |
| **Database** | Room (Android SQLite) | mare-store (JSONL) |
| **UI** | Android Compose | mare-tui (ratatui) |
| **Platform** | Android only | Cross-platform (Windows/Linux/macOS) |
| **Extensibility** | Compile-time (Kotlin classes) | Runtime (Lua hot-reload) |
| **ACP support** | ❌ None | ✅ Native (`mare acp`) |
| **CLI/TUI** | ❌ None | ✅ Native |

---

## Connecting mare to Android "Brain"

### Strategy 1: Android as ACP Agent (RECOMMENDED)

```
Desktop mare CLI (ACP client)
    ↓ WebSocket (ws://localhost:8765)
Android ACP Server
    ↓
Android AgentEngine (Kotlin agent brain)
```

**Pros:**
- ✅ Reuses Android agent logic (no porting)
- ✅ One brain, two interfaces (Android UI + desktop CLI)
- ✅ Android-specific tools (phone control, reminders, contacts) stay on Android
- ✅ Desktop tools (shell, file ops) stay on desktop

**Cons:**
- ⚠️ Android must run ACP server on background service
- ⚠️ WebSocket adds latency vs. stdio

### Strategy 2: Shared Database (simpler)

```
Android `:app` → SQLite DB ← mare CLI
```

**Pros:**
- ✅ Simple (no network)
- ✅ Shared session history

**Cons:**
- ❌ No real-time streaming
- ❌ Requires sync mechanism (Syncthing or cloud)

### Strategy 3: Fork mare + Port Android Agent to Lua

```
mare CLI (Lua plugins)
    ↓
Android agent logic ported to Lua
```

**Pros:**
- ✅ Fully cross-platform
- ✅ Hot-reloadable agent logic

**Cons:**
- ❌ Huge porting effort (8k lines Kotlin → Lua)
- ❌ Lua is slower than Kotlin JVM
- ❌ Loses Android-specific tools

---

## Effort Estimates

### Option A: Fork mare + Android ACP Server (RECOMMENDED)

| Task | Effort | Description |
|------|--------|-------------|
| **1. Fork mare** | 1 hour | Clone, rename, test build |
| **2. Android ACP server** | 2-3 days | Add WebSocket ACP server to Android `:app` |
| **3. mare plugin for Android** | 1 day | Lua plugin to connect to Android WebSocket |
| **4. Test end-to-end** | 1 day | mare CLI → Android WebSocket → Android agent |
| **Total** | **4-5 days** | Minimal porting, reuses Android agent |

### Option B: Fork mare + Shared Database

| Task | Effort |
|------|--------|
| **1. Fork mare** | 1 hour |
| **2. Shared SQLite schema** | 1-2 days |
| **3. Sync mechanism** | 1 day |
| **Total** | **2-3 days** |

**BUT:** No real-time streaming, Android and desktop diverge

### Option C: Fork mare + Port Android to Lua

| Task | Effort |
|------|--------|
| **1. Fork mare** | 1 hour |
| **2. Port agent loop** | 3-4 days |
| **3. Port tools** | 5-7 days |
| **4. Port providers** | 2-3 days |
| **Total** | **10-14 days** |

**BUT:** Loses Android-specific tools, Lua is slower

---

## Concerns & Risks

### 1. Rust 1.100.0 Requirement (Bleeding Edge)
- **Issue:** mare requires Rust 1.100.0, which isn't released yet (latest stable is 1.83.0)
- **Impact:** May hit unstable toolchain issues
- **Mitigation:** Wait for Rust 1.100.0 stable release, or patch mare to use 1.83.0

### 2. Large Dependency Tree
- **Issue:** mare has 100+ dependencies (mlua, tokio, ratatui, agent-client-protocol, etc.)
- **Impact:** Slow builds, large binary (~30-50 MB)
- **Mitigation:** Accept it (industry-standard for Rust CLI tools)

### 3. Lua Scripting Layer
- **Issue:** Lua adds complexity vs. pure Rust
- **Impact:** Steeper learning curve
- **Mitigation:** mare's Lua is well-documented, hot-reload is powerful

### 4. Android ACP Server Implementation
- **Issue:** Android doesn't have ACP server yet
- **Impact:** Need to implement it (2-3 days)
- **Mitigation:** Use official `agent-client-protocol` Kotlin SDK

---

## Recommendations

### ✅ **PRIMARY RECOMMENDATION: Fork mare + Android as ACP Agent**

**Why:**
1. **90% done** — mare already has ACP, TUI, CLI, RPC, sandboxing, plugin system
2. **Minimal porting** — 4-5 days vs. 10-15 days (porting Android to Rust/Lua)
3. **One brain** — Android agent logic stays intact, desktop CLI wraps it
4. **Extensible** — Lua plugins for Android-specific integration

**Next Steps:**
1. ✅ Fork mare to `yl-agent-cli` (rename in Cargo.toml, README, docs)
2. ✅ Add Android ACP server (WebSocket on port 8765)
3. ✅ Create mare Lua plugin to connect to Android WebSocket
4. ✅ Test end-to-end: mare CLI → Android WebSocket → Android agent
5. ✅ Share sessions (mare writes to Android SQLite via ACP or shared DB)

---

## Alternative Considerations

### If mare is Too Complex

**Simpler options:**
1. **motosan-dev/acp-cli** (Rust) — Minimal CLI, no TUI, good reference
2. **Rig (0xPlaygrounds/rig)** — LLM library + Bevy plugin agent (9.3k stars, mature)

**But:**
- ⚠️ motosan-dev/acp-cli is headless only (no TUI)
- ⚠️ Rig's agent is new (library is mature, agent is in preview)

**Verdict:** mare is the best balance (complete agent + TUI + extensibility)

---

## Conclusion

**Mare is an excellent choice for fork:**
- ✅ Complete ACP implementation
- ✅ Cross-platform CLI/TUI
- ✅ Extensible Lua plugin system
- ✅ Rust safety boundary (sandboxing, trust, snapshots)
- ✅ Apache 2.0 license
- ✅ Well-documented

**Best path forward:**
1. Fork mare → `yl-agent-cli`
2. Add Android ACP server (WebSocket)
3. Connect mare to Android via Lua plugin
4. Keep Android agent brain intact (no porting)

**Estimated effort:** 4-5 days (vs. 10-15 days porting Android to Rust)

---

## Appendix: mare vs. Android Feature Matrix

| Feature | Android `:app` | mare | Implementation Path |
|---------|---------------|------|-------------------|
| **Agent loop** | ✅ AgentEngine.kt | ✅ agent.lua | Reuse Android via ACP |
| **Tools (file ops)** | ✅ Kotlin | ✅ Lua | mare handles desktop files |
| **Tools (shell)** | ✅ Kotlin | ✅ Lua | mare handles desktop shell |
| **Tools (phone control)** | ✅ Kotlin | ❌ | Android-only, via ACP |
| **Tools (reminders)** | ✅ Kotlin | ❌ | Android-only, via ACP |
| **LLM providers** | ✅ Kotlin | ✅ Lua | mare has OpenAI/Anthropic/Google |
| **Context compaction** | ✅ Kotlin | ✅ Lua | mare has compact.lua |
| **Subagents** | ✅ Kotlin | ✅ Lua | mare has subagent.lua |
| **MCP client** | ✅ Kotlin | ✅ Lua | mare has mcp.lua |
| **Session persistence** | ✅ Room | ✅ JSONL | Shared SQLite via ACP or sync |
| **UI** | ✅ Compose | ✅ ratatui | Separate UIs |
| **CLI/TUI** | ❌ | ✅ | mare provides this |
| **ACP support** | ❌ | ✅ | Add to Android (2-3 days) |
| **Sandboxing** | ❌ | ✅ | mare provides this |
| **Hot reload** | ❌ | ✅ | mare provides this |

---

**Report compiled:** 2026-12-02  
**Review status:** ✅ COMPLETE — RECOMMEND FORK
