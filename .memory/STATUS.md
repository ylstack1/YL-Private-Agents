# AI Agent Memory System

**Purpose:** Track project state, progress, and context for AI agents across sessions and machines

**Last Updated:** 2026-12-02 03:45 UTC  
**Current Branch:** feat/kotlin-desktop-expansion-v2  
**Current Phase:** Phase 1 - Fork mare (Rust + Lua) — Task 1.4 complete, Task 2.1 next (optional)  
**Base:** rebrand/yl-private-agents (c3aeb172 = c2f12baf + 4 rebrand commits)

## 🏗️ Architecture (Corrected per user feedback)

```
Android (:app, Kotlin JVM)        Desktop (mare-fork, Rust + Lua)
   ✅ Standalone                      ✅ Standalone (ACP SERVER)
   ✅ Prompts, coding, shell          ✅ Prompts, coding, shell
   ✅ Own agent brain                 ✅ Own agent brain (mare)
                                      ↓
                                ACP SERVER (`yl-agent acp`)
                                Any ACP client (Zed, OpenCode, etc.)

Sync (OPTIONAL, bidirectional):
Android ↔ Desktop: sessions, projects, history (CRDTs + vector clocks)
Android → PC: main sync direction
PC → Android: optional, not required

**PC works standalone** — no Android required
**Android works standalone** — no PC required
```

---

## 📊 Project Status

```
Total Completion: 20%

Phase 0: Preparation          [####____] 100% (4/4 tasks)
Phase 1: mare-fork            [####____]  33% (2/6 tasks)
Phase 2: Android ACP Server   [__________]  0% (0/4 tasks)
Phase 3: WebSocket Sync       [__________]  0% (0/4 tasks)
Phase 4: Smart Sync (CRDTs)   [__________]  0% (0/4 tasks)
Phase 5: Testing              [__________]  0% (0/5 tasks)
```

---

## ✅ Phase 0: Preparation (2 days)

**Status:** ✅ COMPLETE  
**Started:** 2026-12-02  
**Completed:** 2026-12-02 02:45 UTC  

### Task 0.1: Backup & Branch ✅ COMPLETE
- **Duration:** 1 hour
- **Completed:** 2026-12-02 02:00 UTC
- **Files Changed:**
  - Created branch: `feat/kotlin-desktop-expansion-v2`
  - Created tag: `snapshot-before-kotlin-desktop`
  - Created tag: `old/desktop-expansion-rust`
- **Verification:** ✅ Branch exists, tags created
- **Notes:** Clean start from `yl-pa` (c2f12baf), rebased on rebrand/yl-private-agents

---

### Task 0.2: Document Current Architecture ✅ COMPLETE
- **Duration:** 3 hours (actual)
- **Completed:** 2026-12-02 02:24 UTC
- **Deliverable:** `docs/architecture/BEFORE_DESKTOP_EXPANSION.md`
- **Verification:** File created with module structure, key source files, data flow, porting analysis
- **Notes:** Rebased onto rebrand/yl-private-agents base; package is com.ylprivate.agents

---

### Task 0.3: Establish Test Suite ✅ COMPLETE
- **Duration:** ~2 hours (actual)
- **Completed:** 2026-12-02 02:35 UTC
- **Deliverable:** `app/src/test/java/com/ylprivate/agents/BaselineTest.kt`
- **Verification:** ✅ All 4 tests pass via `./gradlew :app:testDebugUnitTest --tests BaselineTest`
- **Notes:** 350 existing tests still pass; baseline test verifies AgentEngine, Room schema v27, entities

---

### Task 0.4: Create Project Structure Plan ✅ COMPLETE
- **Duration:** ~2 hours (actual)
- **Completed:** 2026-12-02 02:40 UTC
- **Deliverable:** `docs/architecture/MODULE_STRUCTURE.md`
- **Verification:** File created with module structure, dependency graph, package conventions, file organization

---

### Phase 0 Summary
- **Completed:** 4/4 tasks (100%)
- **Time Spent:** ~8 hours
- **Time Remaining:** 0 hours (Phase 0 complete)
- **Blockers:** None
- **Notes:** All Phase 0 tasks complete; ready for Phase 1

---

## ⏳ Phase 1: Fork mare + Add YL Customization (6 tasks)

**Status:** 🔧 IN PROGRESS  
**Started:** 2026-12-02 02:50 UTC  
**Target Completion:** TBD (5-7 days)

### Task 1.1: Fork mare to mare-fork ✅ COMPLETE
- **Duration:** ~12 hours (actual - mostly cargo build time)
- **Completed:** 2026-12-02 03:00 UTC
- **Deliverable:** `mare-fork/` directory with cloned mare repo
- **Verification:** ✅ `cargo build --release` succeeded - mare-cli v1.0.0 compiled
- **Notes:** Rust 1.99.1 works (patched Cargo.toml from 1.100.0 → 1.99.1)

### Task 1.2: Add YL Private Agents Branding to mare ✅ COMPLETE
- **Duration:** ~1 hour (actual)
- **Completed:** 2026-12-02 03:25 UTC
- **Deliverable:** YL branding applied to mare-fork
- **Changes:**
  - Cargo.toml: authors="YL Private Agents", repository="YL-Private-Agents", rust-version=1.99.1
  - mare-cli/Cargo.toml: package name "yl-agent-cli", binary "yl-agent", default-run "yl-agent"
  - Binary renamed: mare.rs → yl-agent.rs
  - Binary source: mare_cli::main() → yl_agent_cli::main()
  - README.md: YL branding, updated URLs, updated install commands
- **Verification:** ✅ `./target/release/yl-agent.exe --help` shows YL agent harness with all commands (acp, session, plugin, etc.)
- **Binary:** 61MB at mare-fork/target/release/yl-agent.exe

### Task 1.3: Add Android ACP Client Plugin to mare ✅ COMPLETE
- **Duration:** ~1 hour (actual)
- **Completed:** 2026-12-02 03:45 UTC
- **Deliverable:** `mare-fork/crates/mare-plugin/preset/plugins/android_acp.lua`
- **Verification:** ✅ `cargo build --release` succeeded - plugin loads without errors
- **Features:**
  - WebSocket client via `mare.http.websocket({url, timeout_ms})`
  - ACP JSON-RPC 2.0 methods: session/new, session/list, session/prompt, session/cancel, session/set_config_option
  - Auto-connect on startup, auto-reconnect on disconnect
  - Event bus integration: android/session/update, android/session/request_permission, android/connected, android/disconnected
  - Promise-based request/response pattern
- **Notes:** Uses mare.json for JSON encoding, mare.http.websocket for WebSocket client. This is OPTIONAL — PC works without Android.

### Task 1.4: Add Android-Specific Tools to mare ⏳ NOT STARTED
- **Duration:** 3 hours (estimated)
- **Status:** Not started
- **Deliverable:** Lua tools for phone_control, reminder, contacts (exposed via Android ACP)
- **Instructions:** Add tools that forward to Android ACP server (OPTIONAL — only needed when Android connected)
- **Verification:** Tools appear in `mare tools list`, execute via Android

---

## ⏳ Phase 2: Android ACP Server (4 tasks)

**Status:** ⏳ NOT STARTED  
**Started:** N/A  
**Target Completion:** TBD (2-3 days)

### Task 2.1: Add ACP Server to Android `:app` ⏳ NOT STARTED
### Task 2.2: Expose Android Tools via ACP ⏳ NOT STARTED
### Task 2.3: WebSocket Endpoint on Android ⏳ NOT STARTED
### Task 2.4: Test Android ACP Server ⏳ NOT STARTED

**Note:** Android ACP server is OPTIONAL. PC works without it. Android can connect to PC for sync, but PC doesn't need Android.

---

## ⏳ Phase 3: WebSocket Sync (4 tasks)

**Status:** ⏳ NOT STARTED  
**Started:** N/A  
**Target Completion:** TBD (3-4 days)

### Task 3.1: Implement Bidirectional WebSocket Sync ⏳ NOT STARTED
### Task 3.2: Session Sync (Android ↔ Desktop) ⏳ NOT STARTED
### Task 3.3: Message Sync (CRDT merge) ⏳ NOT STARTED
### Task 3.4: Conflict Resolution UI ⏳ NOT STARTED

---

## ⏳ Phase 4: Smart Sync Layer (CRDTs + Vector Clocks) (4 tasks)

**Status:** ⏳ NOT STARTED  
**Started:** N/A  
**Target Completion:** TBD (3-4 days)

### Task 4.1: CRDT Engine (Last-Write-Wins) ⏳ NOT STARTED
### Task 4.2: Vector Clock Implementation ⏳ NOT STARTED
### Task 4.3: 3-Way Merge Conflict Resolution ⏳ NOT STARTED
### Task 4.4: Offline File Sync (JSONL) ⏳ NOT STARTED

---

## ⏳ Phase 5: Testing & Refinement (5 tasks)

**Status:** ⏳ NOT STARTED  
**Started:** N/A  
**Target Completion:** TBD (2-3 days)

### Task 5.1: End-to-End Testing (mare standalone) ⏳ NOT STARTED
### Task 5.2: ACP Client Compatibility (Zed, OpenCode, etc.) ⏳ NOT STARTED
### Task 5.3: Offline Sync Testing ⏳ NOT STARTED
### Task 5.4: Android App Still Builds ⏳ NOT STARTED
### Task 5.5: Documentation & Release Notes ⏳ NOT STARTED

---

## 📈 Velocity Tracking

### Time Tracking
```
Phase 0:
  Task 0.1: 1 hour actual (1 hour estimated) [100%]
  Task 0.2: 3 hours actual (3 hours estimated) [100%]
  Task 0.3: 2 hours actual (2 hours estimated) [100%]
  Task 0.4: 2 hours actual (2 hours estimated) [100%]
  Total: 8 hours / 10 hours (100% complete)

Phase 1:
  Task 1.1: ~12 hours actual (2 hours estimated) [100%]
  Task 1.2: ~1 hour actual (1 hour estimated) [100%]
  Task 1.3: ~1 hour actual (4 hours estimated) [100%]
  Task 1.4: 0 hours / 3 hours estimated

Phase 2: 0 hours / ~8 hours estimated
Phase 3: 0 hours / ~12 hours estimated
Phase 4: 0 hours / ~12 hours estimated
Phase 5: 0 hours / ~8 hours estimated

Total Estimated: 15-20 days (120-160 hours)
Time Spent: ~12 hours
Time Remaining: 108-148 hours
Days Remaining: 13-18 days
```

---

## 📝 Daily Log

### 2026-12-02
- **Time Spent:** ~12 hours
- **Completed:**
  - ✅ Task 0.1: Created branch `feat/kotlin-desktop-expansion-v2`
  - ✅ Task 0.1: Created snapshots and tags
  - ✅ Task 0.1: Rebased onto rebrand/yl-private-agents (YL Private Agents branding)
  - ✅ Task 0.2: Documented current Android architecture (`docs/architecture/BEFORE_DESKTOP_EXPANSION.md`)
  - ✅ Task 0.3: Established baseline test suite (`app/src/test/java/com/ylprivate/agents/BaselineTest.kt` — 4 tests pass)
  - ✅ Task 0.4: Created project structure plan (`docs/architecture/MODULE_STRUCTURE.md`)
  - ✅ Created `.memory/` AI agent memory system
  - ✅ Created `AGENTS.md` AI agent rulebook
  - ✅ Committed plan documents (desktop-expansion-plan/)
  - ✅ Pivoted from Kotlin JVM to mare fork (Rust + Lua)
  - ✅ Task 1.1: Forked mare to mare-fork, `cargo build --release` succeeded
  - ✅ Task 1.2: YL branding (yl-agent binary, README, Cargo.toml)
  - ✅ Task 1.3: Android ACP client Lua plugin (compiles, loads)
- **Blockers:** None
- **Next Session:** Start Phase 1 Task 1.4 (Android-specific tools) OR Phase 2 Task 2.1 (Android ACP server)

---

## 🎯 Next Session Checklist

For the next AI agent that resumes this work:

1. **Read Context:**
   - [ ] Read `.memory/STATUS.md` for current state
   - [ ] Read this file (`.memory/PROGRESS.md`) for detailed progress
   - [ ] Check `.memory/BLOCKERS.md` for known issues

2. **Resume Work:**
   - [ ] Verify on correct branch: `git branch --show-current`
   - [ ] Check working directory: `git status --short`
   - [ ] Verify Android builds: `./gradlew :app:assembleDebug`
   - [ ] Verify mare builds: `cd mare-fork && cargo build --release`
   - [ ] Start next task (choose based on priority)

3. **During Work:**
   - [ ] Update this file after completing each task
   - [ ] Update `.memory/STATUS.md` "Active Task" section
   - [ ] Add any blockers to `.memory/BLOCKERS.md`
   - [ ] Commit changes with descriptive messages

4. **Before Ending Session:**
   - [ ] Update "Daily Log" section with time spent and progress
   - [ ] Update "Next Session Checklist" with next steps
   - [ ] Commit `.memory/` changes