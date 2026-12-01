# Known Blockers & Issues

**Last Updated:** 2026-12-02 03:45 UTC

---

## 🚫 Active Blockers

**Status:** ✅ None

Currently no blockers preventing progress on Phase 1 (mare fork).

---

## ⚠️ Potential Issues

### Issue 1: mare Rust Toolchain (1.100.0 Required)
**Severity:** Low  
**Discovered:** 2026-12-02  
**Phase:** Phase 1 (Fork mare)

**Description:**
mare requires Rust 1.100.0 (bleeding edge, not yet stable as of late 2026).

**Impact:**
- May need to wait for stable release or patch mare for older Rust
- Build may fail on older toolchains

**Workaround:**
1. Install Rust 1.100.0 via rustup
2. Or patched Cargo.toml to support Rust 1.99.1+ (already done)
3. Test on Windows/macOS/Linux

**Status:** ✅ Resolved (patched to 1.99.1, builds successfully)

**References:**
- mare Cargo.toml: `rust-version = "1.99.1"` (patched)
- Rust toolchain: https://rustup.rs/

---

### Issue 2: Android App Must Stay Buildable
**Severity:** High  
**Discovered:** 2026-12-02  
**Phase:** All phases

**Description:**
Android `:app` must continue building at all times. No refactoring of Android agent logic (stays as-is).

**Impact:**
- Cannot port Android AgentEngine to mare
- Android stays as Kotlin JVM with optional ACP server added
- Desktop mare is separate standalone codebase

**Workaround:**
1. Add ACP server to Android `:app` (new module, doesn't break existing)
2. Keep Android AgentEngine unchanged
3. Verify `./gradlew :app:assembleDebug` after each change

**Status:** ✅ Accepted constraint (see AGENTS.md Rule 1)

**References:**
- AGENTS.md Rule 1: Never break `:app`
- AGENTS.md Rule 6: One feature per commit

---

### Issue 3: mare Lua Plugin System Complexity
**Severity:** Low  
**Discovered:** 2026-12-02  
**Phase:** Phase 1 (Add YL Customization)

**Description:**
mare uses Lua 5.5 plugins via mlua. Adding YL-specific tools requires Lua programming knowledge.

**Impact:**
- Learning curve for Lua plugin development
- Debugging Lua plugins is harder than Rust

**Workaround:**
1. Start with mare's built-in plugins (read_file, write_file, bash, etc.)
2. Add YL-specific tools as Lua plugins incrementally
3. Use mare's `/reload` for hot-reload testing

**Status:** ⏳ Planned mitigation (Phase 1 Task 1.4)

**References:**
- mare Lua API: `docs/en/extend/lua-api.md`
- mare plugins: `crates/mare-plugin/preset/plugins/`

---

### Issue 4: Two Different Codebases (Android Kotlin JVM ≠ mare Rust/Lua)
**Severity:** Medium  
**Discovered:** 2026-12-02  
**Phase:** Phase 3 (WebSocket Sync)

**Description:**
Android app is Kotlin JVM, Desktop is mare (Rust + Lua). They are separate codebases with separate agent brains.

**Impact:**
- "Same brain" achieved via sync protocol (ACP + CRDTs), not shared code
- Android tools and mare tools are separate implementations
- Session data format differs (Room SQLite vs mare JSONL)

**Workaround:**
1. PC works standalone without Android
2. Android works standalone without PC
3. Sync is optional bridge (WebSocket + CRDTs + vector clocks)
4. Android → PC is main sync direction; PC → Android is optional

**Status:** ✅ Accepted architecture (DECISIONS.md Decision 6)

**References:**
- Decision: `.memory/DECISIONS.md` Decision 6
- Architecture: `docs/desktop-expansion-plan/SMART_SYNC_ARCHITECTURE.md`

---

### Issue 5: Room Schema v27 ↔ mare JSONL Session Format
**Severity:** Medium  
**Discovered:** 2026-12-02  
**Phase:** Phase 3 (WebSocket Sync)

**Description:**
Android uses Room ORM (schema v27, SQLite). mare uses JSONL session files. Need conversion layer for session sync.

**Impact:**
- Session migration between Android and Desktop requires format conversion
- Schema drift causes sync failures
- Need to map Room entities to mare session records

**Workaround:**
1. Define canonical session schema (shared between Android and mare)
2. Android exports sessions to JSONL (mare format)
3. mare imports JSONL sessions
4. CRDT merge resolves conflicts
5. Add schema parity test

**Status:** ⏳ Planned mitigation (Phase 3 Task 3.2)

**References:**
- Android schema: `app/src/main/java/com/ylprivate/agents/data/db/AppDatabase.kt`
- mare sessions: `mare-fork/crates/mare-store/`
- Plan: `docs/desktop-expansion-plan/SMART_SYNC_ARCHITECTURE.md`

---

## 🔧 Resolved Issues

**Status:** ✅ 1 resolved

### Issue 0: mare Rust Toolchain Version
**Resolved:** Patched Cargo.toml `rust-version` from `1.100.0` to `1.99.1`  
**Verification:** `cargo build --release` succeeded with Rust 1.99.1  
**Files Changed:** `mare-fork/Cargo.toml`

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
Potential Issues:   5
Resolved Issues:    1

By Severity:
  Critical: 0
  High:     1
  Medium:   2
  Low:      2
```

---

**END OF BLOCKERS LOG**

**Next Update:** When discovering new blockers or resolving existing ones