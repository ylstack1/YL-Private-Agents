# Desktop Expansion Plan

**Project:** YL-Private-Agents  
**Goal:** Expand Android-only agent to cross-platform (Android + Desktop) with smart bidirectional sync  
**Date Created:** 2026-12-02  
**Status:** Planning Phase

---

## 📂 Documentation Structure

```
docs/desktop-expansion-plan/
├─ README.md                        ← You are here (overview)
├─ IMPLEMENTATION_PLAN.md           ← 📋 Main execution guide (START HERE)
├─ SMART_SYNC_ARCHITECTURE.md       ← 🏗️ Architecture & design decisions
├─ MARE_REVIEW_REPORT.md            ← 🔍 Research: Why not fork mare
└─ (future: phase completion reports)
```

---

## 🎯 Quick Start

### For Human Developers

1. **Read this first:** `IMPLEMENTATION_PLAN.md` (20 min skim)
2. **Understand architecture:** `SMART_SYNC_ARCHITECTURE.md` (15 min)
3. **Start Phase 0:** Follow `IMPLEMENTATION_PLAN.md` Phase 0 tasks (2 days)
4. **Execute phases:** Phase 1 → Phase 2 → Phase 3 → Phase 4 (3-4 weeks)

### For AI Assistants

1. **Open:** `IMPLEMENTATION_PLAN.md`
2. **Execute:** Each phase sequentially
3. **Verify:** Run verification commands after each task
4. **Document:** Use daily progress template

---

## 📋 Document Summaries

### 1. IMPLEMENTATION_PLAN.md (35 KB) — **START HERE**

**Purpose:** Complete step-by-step implementation guide  
**Audience:** Developers (human or AI)  
**Contains:**
- Phase 0: Preparation (2 days)
- Phase 1: Shared `:engine-core` module (5-7 days)
- Phase 2: Desktop `:desktop-jvm` module (5-7 days)
- Phase 3: Sync layer with CRDTs (5-7 days)
- Phase 4: Testing & refinement (2-3 days)
- Code snippets (copy-paste ready)
- Reference file mappings
- Verification commands
- Troubleshooting guide
- Daily progress template
- Final checklist

**Use when:** You need to know *what to do* and *how to do it*

---

### 2. SMART_SYNC_ARCHITECTURE.md (22 KB)

**Purpose:** Architectural decisions & sync design  
**Audience:** Architects, senior developers  
**Contains:**
- Why shared Kotlin JVM (not mare fork)
- How smart sync works (CRDTs, vector clocks, 3-way merge)
- Bidirectional sync (Android ↔ Desktop)
- Offline-first design
- Environment-aware tools
- Sync scenarios & conflict resolution

**Use when:** You need to understand *why* decisions were made

---

### 3. MARE_REVIEW_REPORT.md (12 KB)

**Purpose:** Research & decision rationale  
**Audience:** Stakeholders, reviewers  
**Contains:**
- mare code review (Rust + Lua agent harness)
- Why we didn't fork mare
- Comparison: mare vs Android vs Shared Kotlin JVM
- Effort estimates for each approach
- Alternative considerations

**Use when:** Someone asks "why didn't we just fork mare?"

---

## 🏗️ High-Level Architecture

### Current State (Before)
```
YL-Private-Agents/
└─ app/              ← Android only (Kotlin + Compose)
   ├─ agent/         ← AgentEngine.kt (2,863 lines)
   ├─ tools/         ← 62 tools
   ├─ llm/           ← 26 providers
   └─ data/db/       ← Room SQLite
```

### Target State (After)
```
YL-Private-Agents/
├─ engine-core/      ← NEW: Shared Kotlin JVM (agent brain)
│  ├─ agent/         ← AgentEngine (same on Android & Desktop)
│  ├─ tools/         ← ToolRegistry (environment-aware)
│  ├─ llm/           ← ProviderRegistry
│  └─ sync/          ← CRDTs + Vector Clocks + Smart Merge
├─ app/              ← Android (depends on :engine-core)
│  ├─ ui/            ← Compose UI
│  ├─ data/db/       ← Room SQLite (syncs with Desktop)
│  └─ platform/      ← AndroidPlatform adapter
└─ desktop-jvm/      ← NEW: Desktop CLI/TUI (depends on :engine-core)
   ├─ ui/            ← Lanterna TUI
   ├─ data/db/       ← JDBC SQLite (syncs with Android)
   └─ platform/      ← DesktopPlatform adapter
```

---

## 🎯 Success Criteria

✅ **Same brain** — Identical agent logic runs on Android & Desktop  
✅ **Smart sync** — Git-like merge with CRDTs, offline-capable  
✅ **Bidirectional** — Android ↔ Desktop (either initiates)  
✅ **Environment-aware** — Android tools on Android, desktop tools on Desktop  
✅ **Standalone** — Works offline, syncs when connected  
✅ **No conflicts** — Smart merge resolves most conflicts automatically  

---

## 📊 Timeline

| Phase | Duration | Description |
|-------|----------|-------------|
| Phase 0 | 2 days | Preparation (backup, branch, test suite) |
| Phase 1 | 5-7 days | Shared `:engine-core` module |
| Phase 2 | 5-7 days | Desktop `:desktop-jvm` module |
| Phase 3 | 5-7 days | Sync layer (CRDTs + transports) |
| Phase 4 | 2-3 days | Testing & refinement |
| **Total** | **3-4 weeks** | Full implementation |

---

## 🚀 Getting Started

### Step 1: Backup Current State
```bash
git tag backup-before-desktop-expansion
```

### Step 2: Create Feature Branch
```bash
git checkout yl-pa
git checkout -b feat/desktop-expansion
git push -u origin feat/desktop-expansion
```

### Step 3: Open Implementation Plan
```bash
code docs/desktop-expansion-plan/IMPLEMENTATION_PLAN.md
```

### Step 4: Follow Phase 0
See `IMPLEMENTATION_PLAN.md` → Phase 0: Preparation

---

## 📝 Progress Tracking

### Phase Completion Checklist

- [ ] **Phase 0: Preparation** (2 days)
  - [ ] Branch created
  - [ ] Current architecture documented
  - [ ] Baseline tests established
  - [ ] Module structure planned

- [ ] **Phase 1: :engine-core** (5-7 days)
  - [ ] Module created
  - [ ] Platform abstraction created
  - [ ] AgentEngine ported
  - [ ] ToolRegistry ported
  - [ ] ProviderRegistry ported
  - [ ] Android integration complete

- [ ] **Phase 2: :desktop-jvm** (5-7 days)
  - [ ] Module created
  - [ ] Lanterna TUI working
  - [ ] JDBC SQLite working
  - [ ] Desktop can run agent sessions

- [ ] **Phase 3: Sync Layer** (5-7 days)
  - [ ] CRDTs + Vector Clocks implemented
  - [ ] WebSocket sync working
  - [ ] File sync working
  - [ ] Conflict resolution UI working
  - [ ] Android ↔ Desktop sync verified

- [ ] **Phase 4: Production Ready** (2-3 days)
  - [ ] All tests pass
  - [ ] Documentation complete
  - [ ] Release notes written
  - [ ] Merge to `yl-pa` branch

---

## 🔧 Key Technologies

### Shared (:engine-core)
- **Language:** Kotlin JVM 2.0.0
- **Coroutines:** kotlinx-coroutines-core 1.9.0
- **Serialization:** kotlinx-serialization-json 1.7.3
- **HTTP:** OkHttp 4.12.0
- **WebSocket:** Ktor 2.3.12

### Android (:app)
- **UI:** Jetpack Compose 1.7.3
- **Database:** Room 2.6.1
- **Secrets:** Android Keystore

### Desktop (:desktop-jvm)
- **TUI:** Lanterna 3.1.1
- **Database:** JDBC SQLite 3.44.1
- **CLI:** Clikt 4.2.1
- **Secrets:** JNA (Windows Credential Manager / Linux Secret Service)

---

## 📚 Additional Resources

### Internal Documentation
- `app/src/main/java/com/androidharness/app/agent/AgentEngine.kt` — Current Android agent (2,863 lines)
- `app/src/main/java/com/androidharness/app/tools/` — Current tools (62 files)
- `app/src/main/java/com/androidharness/app/llm/` — Current providers (26 files)

### External References
- [CRDTs Explained](https://crdt.tech/)
- [Vector Clocks](https://en.wikipedia.org/wiki/Vector_clock)
- [Lanterna TUI](https://github.com/mabe02/lanterna)
- [Ktor WebSocket](https://ktor.io/docs/websocket.html)

---

## 💡 Tips for Success

### For Developers
1. ✅ **Read IMPLEMENTATION_PLAN.md first** — Don't skip Phase 0
2. ✅ **Follow phases sequentially** — Don't jump ahead
3. ✅ **Run verification commands** — Test after each task
4. ✅ **Keep Android building** — Never break `:app` module
5. ✅ **Document progress** — Use daily progress template

### For AI Assistants
1. ✅ **Each task is self-contained** — Code snippets + verification
2. ✅ **Reference files mapped** — Know where to look
3. ✅ **Clear success criteria** — Know when task is done
4. ✅ **Troubleshooting guide** — Common issues documented
5. ✅ **Final checklist** — Track overall progress

---

## 🆘 Support

### If You Get Stuck
1. Check `IMPLEMENTATION_PLAN.md` → Troubleshooting Guide
2. Review `SMART_SYNC_ARCHITECTURE.md` → Architecture decisions
3. Check reference files in Android `:app` module
4. Run verification commands to isolate issue

### If Architecture Unclear
1. Read `SMART_SYNC_ARCHITECTURE.md`
2. Review diagrams in that document
3. Understand "why" before "how"

---

## 📋 Change Log

### 2026-12-02 — Initial Planning
- ✅ Research completed (mare review)
- ✅ Architecture decided (shared Kotlin JVM)
- ✅ Implementation plan created
- ✅ Documentation organized

### Next Milestone
- ⏳ Phase 0 completion (2 days)
- ⏳ Branch `feat/desktop-expansion` ready

---

## ✅ Final Notes

This plan represents **3-4 weeks of work** to expand YL-Private-Agents from Android-only to a true cross-platform agent with smart bidirectional sync.

**The goal:** One brain, two devices, smart sync, no conflicts.

**The approach:** Shared Kotlin JVM engine + platform adapters + CRDTs.

**The result:** Android and Desktop run the **same agent logic**, with environment-aware tools and smart conflict-free sync.

---

**Ready to start?** Open `IMPLEMENTATION_PLAN.md` and begin Phase 0!
