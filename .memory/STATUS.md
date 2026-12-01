# AI Agent Memory System

**Purpose:** Track project state, progress, and context for AI agents across sessions and machines

**Last Updated:** 2026-12-02 02:45 UTC  
**Current Branch:** feat/kotlin-desktop-expansion-v2  
**Current Phase:** Phase 1 - Fork mare (Rust)  
**Base:** rebrand/yl-private-agents (c3aeb172 = c2f12baf + 4 rebrand commits)  
**Architecture:** Android (Kotlin JVM) + Desktop (mare fork, Rust + Lua)  
**Sync:** WebSocket between Android ACP server and mare ACP client

---

## 📊 Project Status

### Overall Progress
```
[####__________________________________] 10% Complete

Phase 0: Preparation          [ Not Started ]
Phase 1: :engine-core         [ Not Started ]
Phase 2: :desktop-jvm         [ Not Started ]
Phase 3: Sync Layer           [ Not Started ]
Phase 4: Testing              [ Not Started ]
```

### Current State
- **Branch:** `feat/kotlin-desktop-expansion`
- **Base Commit:** `c2f12baf` (yl-pa Release 4.0)
- **Latest Commit:** `9d1ba17d` (docs: add desktop expansion plan)
- **Working Directory:** Clean
- **Build Status:** ✅ Android app builds successfully

---

## 🎯 Active Task

**Task:** None (Plan created, Phase 0 not started)  
**Started:** N/A  
**Next Action:** Begin Phase 0 Task 0.2 (Document current architecture)

---

## 📂 Repository Structure

```
YL-Private-Agents/
├─ .memory/                     ← AI agent memory (this folder)
│  ├─ STATUS.md                 ← Current state (this file)
│  ├─ PROGRESS.md               ← Detailed progress tracking
│  ├─ DECISIONS.md              ← Architecture decisions log
│  └─ BLOCKERS.md               ← Known issues and blockers
├─ app/                         ← Android app (Kotlin + Compose) — UNCHANGED
│  ├─ src/main/java/com/ylprivate/agents/
│  └─ src/test/java/com/ylprivate/agents/BaselineTest.kt (4 tests pass)
├─ mare-fork/                   ← NEW: Fork of signalridge/mare (Rust + Lua)
│  ├─ crates/mare-cli/          ← Binary entry point
│  ├─ crates/mare-kernel/       ← Plugin kernel
│  ├─ crates/mare-plugin/       ← Lua runtime + built-in plugins
│  ├─ crates/mare-host/         ← Host + frontends (TUI, RPC, ACP)
│  ├─ crates/mare-tui/          ← Terminal UI (ratatui)
│  └─ crates/mare-protocol/     ← RPC protocol 3.1 + ACP
├─ desktop-sync/                ← NEW: Sync layer (WebSocket + CRDTs)
│  ├─ android-acp-server.kt     ← Android ACP server (WebSocket)
│  └─ sync-coordinator.kt       ← CRDT merge + vector clocks
└─ docs/desktop-expansion-plan/ ← Implementation plan (updated for mare)
   ├─ README.md                 (9.2 KB)
   ├─ IMPLEMENTATION_PLAN.md    (35.8 KB - needs update for mare)
   ├─ SMART_SYNC_ARCHITECTURE.md (22.7 KB - needs update for mare)
   └─ MARE_REVIEW_REPORT.md     (12.9 KB)
```

---

## 📋 Key Files Reference

### Android Agent Files (Source for ACP Server)
```
app/src/main/java/com/ylprivate/agents/agent/AgentEngine.kt
  Lines: 2,863
  Purpose: Main agent loop — will expose as ACP server over WebSocket
  Status: UNCHANGED (Android app not modified)

app/src/main/java/com/ylprivate/agents/tools/ToolRegistry.kt
  Lines: ~69 files
  Purpose: Tool registration — Android-specific tools exposed via ACP
  Status: UNCHANGED

app/src/main/java/com/ylprivate/agents/llm/Llm.kt
  Lines: ~36 files
  Purpose: LLM provider interface — same providers as mare
  Status: UNCHANGED
```

### Plan Documents
```
docs/desktop-expansion-plan/IMPLEMENTATION_PLAN.md
  Purpose: Step-by-step execution guide
  Read: When executing phases

docs/desktop-expansion-plan/SMART_SYNC_ARCHITECTURE.md
  Purpose: Architecture decisions
  Read: When understanding "why"

docs/desktop-expansion-plan/README.md
  Purpose: Overview and quick start
  Read: 5-minute context refresh
```

---

## 🔄 Git State

### Branches
```
✅ feat/kotlin-desktop-expansion  ← CURRENT (HEAD)
   yl-pa                          ← Clean Android baseline
   feat/desktop-expansion         ← Old (Rust/GPUI, not merged)
```

### Tags
```
snapshot-before-kotlin-desktop  ← Points to yl-pa (c2f12baf)
old/desktop-expansion-rust      ← Points to old branch (e0fdd8e0)
```

### Recent Commits
```
9d1ba17d  docs: add desktop expansion plan (Kotlin JVM shared engine)
c2f12baf  Release 4.0 (yl-pa baseline)
```

---

## 🎯 Next Steps (AI Agent Instructions)

### Immediate Next Task
1. **Read Plan:** `docs/desktop-expansion-plan/IMPLEMENTATION_PLAN.md`
2. **Execute:** Phase 0 Task 0.2 (Document current architecture)
3. **Update:** `.memory/PROGRESS.md` after each task

### Phase 0 Checklist
- [ ] Task 0.2: Document current architecture (3 hours)
- [ ] Task 0.3: Establish test suite (4 hours)
- [ ] Task 0.4: Create project structure plan (2 hours)

### Verification Before Starting
```bash
# Verify on correct branch
git branch --show-current
# Should output: feat/kotlin-desktop-expansion

# Verify Android builds
./gradlew :app:assembleDebug
# Should succeed

# Verify working directory clean
git status --short
# Should be empty or only show .memory/ files
```

---

## 💡 Tips for AI Agents

### Reading This File
1. **Always read `.memory/STATUS.md` first** when resuming
2. **Check "Current Phase"** section to know where to start
3. **Read "Active Task"** section to continue work
4. **Follow "Next Steps"** instructions

### Updating This File
1. **Update after each completed task**
2. **Keep "Overall Progress" percentage current**
3. **Update "Active Task" with current work**
4. **Record blockers in `.memory/BLOCKERS.md`**

### File Format Rules
- Use **absolute line numbers** for file references
- Use **commit hashes** for Git references (not "HEAD")
- Use **UTC timestamps** for all dates/times
- Keep **file paths relative** to repository root

---

## 🚨 Important Context

### Project Goal
Expand YL-Private-Agents from Android-only to cross-platform (Android + Desktop) with smart bidirectional sync.

### Architecture Decision
**Shared Kotlin JVM engine** (not mare fork, not Rust)
- Same agent brain on Android & Desktop
- Environment-aware tools (Platform abstraction)
- CRDTs + Vector Clocks for smart sync

### Timeline
- **Total:** 3-4 weeks (19-26 days)
- **Phase 0:** 2 days (preparation)
- **Phase 1:** 5-7 days (:engine-core)
- **Phase 2:** 5-7 days (:desktop-jvm)
- **Phase 3:** 5-7 days (sync layer)
- **Phase 4:** 2-3 days (testing)

---

## 🔗 External References

### Documentation
- Plan Overview: `docs/desktop-expansion-plan/README.md`
- Execution Guide: `docs/desktop-expansion-plan/IMPLEMENTATION_PLAN.md`
- Architecture: `docs/desktop-expansion-plan/SMART_SYNC_ARCHITECTURE.md`

### Key Technologies
- Kotlin JVM 2.0.0
- Jetpack Compose 1.7.3 (Android UI)
- Lanterna 3.1.1 (Desktop TUI)
- Ktor 2.3.12 (WebSocket sync)
- Room 2.6.1 (Android DB)
- JDBC SQLite (Desktop DB)

---

**END OF STATUS**

**Next File to Read:** `.memory/PROGRESS.md` (detailed task tracking)
