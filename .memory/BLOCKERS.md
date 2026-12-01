# Known Blockers & Issues

**Last Updated:** 2026-12-02 02:09 UTC

---

## 🚫 Active Blockers

**Status:** ✅ None

Currently no blockers preventing progress on Phase 0.

---

## ⚠️ Potential Issues

### Issue 1: Android `:app` Has Android Dependencies in Agent Code
**Severity:** Medium  
**Discovered:** 2026-12-02  
**Phase:** Phase 1 (Porting AgentEngine)

**Description:**
`AgentEngine.kt` currently depends on:
- `android.content.Context`
- Android-specific managers (LinuxEnvironmentManager uses Termux)
- CheckpointStore, ImageStore (Android-specific implementations)

**Impact:**
- Cannot directly port `AgentEngine.kt` to `:engine-core` (pure JVM)
- Must extract Android dependencies to `PlatformAdapter`

**Workaround:**
1. Create `PlatformAdapter` interface (Phase 1 Task 1.2)
2. Replace Android-specific constructor params with `PlatformAdapter`
3. Android implements `AndroidPlatform : PlatformAdapter`
4. Desktop implements `DesktopPlatform : PlatformAdapter`

**Status:** ⏳ Planned mitigation (documented in IMPLEMENTATION_PLAN.md Task 1.4)

**References:**
- Source: `app/src/main/java/com/androidharness/app/agent/AgentEngine.kt` lines 251-276
- Plan: `docs/desktop-expansion-plan/IMPLEMENTATION_PLAN.md` Task 1.4 Step 4

---

### Issue 2: Room Schema v27 Must Be Mirrored in JDBC
**Severity:** Medium  
**Discovered:** 2026-12-02  
**Phase:** Phase 2 (Desktop Database)

**Description:**
Android uses Room ORM (schema v27). Desktop uses JDBC SQLite. Schema must stay in sync.

**Impact:**
- Schema drift causes sync failures
- Manual DDL maintenance (no auto-migration)

**Workaround:**
1. Copy Room DDL to `DesktopDatabase.kt`
2. Add schema parity test (compare Room schema vs JDBC schema)
3. Version both with same number (v27)
4. Add migration tests

**Status:** ⏳ Planned mitigation (documented in IMPLEMENTATION_PLAN.md Phase 2)

**References:**
- Android schema: `app/src/main/java/com/androidharness/app/data/db/AppDatabase.kt`
- Plan: `docs/desktop-expansion-plan/IMPLEMENTATION_PLAN.md` Phase 2 Task 2.3

---

### Issue 3: Lanterna TUI May Not Be as Polished as mare
**Severity:** Low  
**Discovered:** 2026-12-02  
**Phase:** Phase 2 (Desktop TUI)

**Description:**
Lanterna is a Java TUI library (not as modern as Rust ratatui used by mare).

**Impact:**
- Desktop TUI may look less polished than mare's TUI
- Java-style API (not Kotlin-idiomatic)

**Workaround:**
- Acceptable tradeoff (Lanterna works with Kotlin JVM)
- Can wrap Lanterna with Kotlin DSL if needed
- Focus on functionality over polish initially

**Status:** ✅ Accepted tradeoff (see DECISIONS.md Decision 3)

**References:**
- Decision: `.memory/DECISIONS.md` Decision 3
- Library: https://github.com/mabe02/lanterna

---

### Issue 4: Desktop Needs JVM Runtime (~150 MB)
**Severity:** Low  
**Discovered:** 2026-12-02  
**Phase:** Phase 2 (Desktop Deployment)

**Description:**
Desktop requires JVM runtime (~150 MB). Not a "native" binary like Rust.

**Impact:**
- Larger download size
- Requires JVM installation

**Workaround:**
- Bundle JDK with installer (jlink for minimal JRE)
- Or require user to install JDK 17+
- Acceptable tradeoff for "same brain" architecture

**Status:** ✅ Accepted tradeoff (see DECISIONS.md Decision 1)

**References:**
- Decision: `.memory/DECISIONS.md` Decision 1
- jlink: https://docs.oracle.com/en/java/javase/17/docs/specs/man/jlink.html

---

## 🔧 Resolved Issues

**Status:** ✅ None yet

(Issues will be moved here as they are resolved)

---

## 📋 Issue Tracking Template

When adding a new issue, use this template:

```markdown
### Issue X: [Short Description]
**Severity:** [Low / Medium / High / Critical]  
**Discovered:** YYYY-MM-DD  
**Phase:** Phase X ([Task Name])

**Description:**
[What is the issue?]

**Impact:**
[How does it affect the project?]

**Workaround:**
[Steps to work around or mitigate]

**Status:** [⏳ Planned / 🔧 In Progress / ✅ Resolved / 🚫 Blocking]

**References:**
- [File paths, line numbers, or external links]
```

---

## 🚨 How to Report Blockers

### For Human Developers
1. Add issue to this file using template above
2. Update severity and status
3. Commit changes: `git add .memory/BLOCKERS.md && git commit -m "docs: add blocker [description]"`
4. If critical, notify team immediately

### For AI Agents
1. **Before starting a task:**
   - Read this file to check for known blockers
   - If blocker affects current task, note it in progress updates

2. **If you discover a blocker:**
   - Add to this file using template above
   - Set severity (Low/Medium/High/Critical)
   - Document workaround if known
   - Update `.memory/PROGRESS.md` with blocker reference

3. **When resolving a blocker:**
   - Move from "Active Blockers" to "Resolved Issues"
   - Document resolution steps
   - Update status to ✅ Resolved

---

## 📊 Blocker Statistics

```
Active Blockers:    0
Potential Issues:   4
Resolved Issues:    0

By Severity:
  Critical: 0
  High:     0
  Medium:   2
  Low:      2
```

---

**END OF BLOCKERS LOG**

**Next Update:** When discovering new blockers or resolving existing ones
