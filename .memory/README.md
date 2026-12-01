# .memory/ System - AI Agent Memory

**Purpose:** Cross-session and cross-machine memory for AI agents

**Created:** 2026-12-02  
**Format:** Markdown-based, line-oriented, AI-readable

---

## 📂 File Structure

```
.memory/
├─ README.md           ← This file (overview)
├─ STATUS.md           ← Current state (read first)
├─ PROGRESS.md         ← Detailed task tracking
├─ DECISIONS.md        ← Architecture decisions log
└─ BLOCKERS.md         ← Known issues and blockers
```

---

## 🎯 Purpose

This `.memory/` system allows AI agents to:
1. ✅ **Resume work** across sessions (even on different machines)
2. ✅ **Understand context** without re-reading entire codebase
3. ✅ **Track progress** systematically
4. ✅ **Record decisions** with rationale
5. ✅ **Avoid blockers** that were already discovered

---

## 📋 File Descriptions

### STATUS.md (Read First)
**Purpose:** High-level current state  
**When to Read:** Always read first when resuming work  
**Contains:**
- Current branch and commit
- Overall progress (percentage)
- Active task
- Next steps
- Key file references
- Git state

**Update Frequency:** After each task completion

---

### PROGRESS.md (Detailed Tracking)
**Purpose:** Task-by-task progress tracking  
**When to Read:** When you need details on what's been done  
**Contains:**
- Phase-by-phase checklist
- Task status (✅ Complete / ⏳ Not Started / 🔧 In Progress)
- Time tracking (estimated vs actual)
- Daily log
- Next session checklist

**Update Frequency:** After each task completion

---

### DECISIONS.md (Architecture Log)
**Purpose:** Record why decisions were made  
**When to Read:** When you need to understand "why"  
**Contains:**
- Key architecture decisions
- Options considered
- Rationale for chosen option
- Consequences and tradeoffs
- References to documentation

**Update Frequency:** When making significant architecture decisions

---

### BLOCKERS.md (Issues Log)
**Purpose:** Known issues and how to work around them  
**When to Read:** Before starting a task  
**Contains:**
- Active blockers (things preventing progress)
- Potential issues (things to watch out for)
- Resolved issues (for reference)
- Workarounds and mitigation strategies

**Update Frequency:** When discovering or resolving blockers

---

## 🤖 AI Agent Workflow

### Starting a New Session

1. **Read STATUS.md**
   ```bash
   cat .memory/STATUS.md
   ```
   - Check "Current Phase" and "Active Task"
   - Read "Next Steps" section
   - Verify Git state matches

2. **Read PROGRESS.md**
   ```bash
   cat .memory/PROGRESS.md
   ```
   - Find next uncompleted task
   - Check task instructions
   - Note time estimates

3. **Read BLOCKERS.md**
   ```bash
   cat .memory/BLOCKERS.md
   ```
   - Check if any blockers affect current task
   - Note workarounds

4. **Verify Context**
   ```bash
   git branch --show-current  # Should be: feat/kotlin-desktop-expansion
   git status --short         # Check working directory
   ./gradlew :app:assembleDebug  # Verify Android builds
   ```

---

### During Work

1. **Update PROGRESS.md** as you complete sub-tasks
2. **Add to BLOCKERS.md** if you discover issues
3. **Record in DECISIONS.md** if you make architecture choices
4. **Commit regularly** with descriptive messages

---

### Ending a Session

1. **Update STATUS.md**
   - Change "Active Task" to current state
   - Update "Overall Progress" percentage
   - Update "Next Steps" for next agent

2. **Update PROGRESS.md**
   - Mark completed tasks as ✅
   - Add entry to "Daily Log"
   - Update "Next Session Checklist"

3. **Commit .memory/ changes**
   ```bash
   git add .memory/
   git commit -m "docs(memory): update progress - completed Task X.Y"
   ```

---

## 📏 Format Rules

To ensure AI-readability:

1. **Use Markdown**
   - Headers (`##`, `###`) for structure
   - Code blocks (` ``` `) for commands
   - Lists for checklists
   - Tables for comparisons

2. **Use Absolute References**
   - File paths: Relative to repo root
   - Line numbers: Absolute (not "around line X")
   - Commit hashes: Full hash (not "HEAD" or "latest")
   - Timestamps: UTC with ISO format

3. **Use Status Symbols**
   - ✅ Complete / Accepted / Resolved
   - ⏳ Not Started / Pending
   - 🔧 In Progress
   - ⚠️ Warning / Potential Issue
   - 🚫 Blocked / Rejected
   - ❌ Failed / Not Applicable

4. **Keep Sections Independent**
   - Each file should be self-contained
   - Cross-reference with explicit file paths
   - Don't assume reader has prior context

5. **Update Timestamps**
   - Use UTC timezone
   - Format: `YYYY-MM-DD HH:MM UTC` or `YYYY-MM-DD`

---

## 🔄 Sync Strategy

### Git Tracking
- ✅ `.memory/` **IS tracked** in Git
- ✅ Commit after each session
- ✅ Pull before starting new session

### Merge Conflicts
If `.memory/` files conflict:
1. **STATUS.md:** Keep newest timestamp
2. **PROGRESS.md:** Merge both daily logs
3. **DECISIONS.md:** Keep both decisions (append)
4. **BLOCKERS.md:** Keep union of all issues

---

## 📊 Example Usage

### Scenario: AI Agent Resumes After 1 Week

```bash
# 1. Pull latest changes
git pull origin feat/kotlin-desktop-expansion

# 2. Read STATUS.md
cat .memory/STATUS.md
# → Sees: "Active Task: Task 0.3 (Establish Test Suite)"
# → Sees: "Phase 0: 50% complete (2/4 tasks)"

# 3. Read PROGRESS.md
cat .memory/PROGRESS.md
# → Sees: Task 0.1 ✅ Complete, Task 0.2 ✅ Complete
# → Sees: Task 0.3 ⏳ Not Started (next to do)

# 4. Read BLOCKERS.md
cat .memory/BLOCKERS.md
# → Sees: No active blockers for Phase 0

# 5. Open task instructions
code docs/desktop-expansion-plan/IMPLEMENTATION_PLAN.md
# → Jump to Phase 0 Task 0.3

# 6. Execute task
# ... (do the work) ...

# 7. Update memory
# Edit .memory/PROGRESS.md: Mark Task 0.3 as ✅ Complete
# Edit .memory/STATUS.md: Update progress to 75%

# 8. Commit
git add .memory/
git commit -m "docs(memory): completed Task 0.3 - baseline tests"
```

---

## 🎓 Tips for AI Agents

### Reading Efficiency
1. **Always read STATUS.md first** — 2 minutes to get oriented
2. **Read PROGRESS.md for details** — Find next task
3. **Read BLOCKERS.md before starting** — Avoid known issues
4. **Read DECISIONS.md when confused** — Understand why

### Writing Discipline
1. **Update after EACH task** — Not just end of session
2. **Be specific** — Use absolute references (file:line, commit hash)
3. **Be concise** — Bullet points over prose
4. **Be honest** — If stuck, record blocker

### Context Preservation
1. **Don't assume prior knowledge** — Explain abbreviations
2. **Link to source files** — Make it easy to verify
3. **Record WHY, not just WHAT** — Future agents need context
4. **Keep it current** — Update timestamps

---

## ✅ Benefits

For AI Agents:
- ✅ Resume work instantly (no re-reading entire codebase)
- ✅ Avoid repeating known mistakes
- ✅ Understand architecture decisions
- ✅ Track progress systematically

For Human Developers:
- ✅ See what AI agents did
- ✅ Understand progress at a glance
- ✅ Review architecture decisions
- ✅ Override or redirect AI work

For Project:
- ✅ Continuity across sessions
- ✅ Knowledge preservation
- ✅ Audit trail of decisions
- ✅ Reproducible progress

---

## 📖 Related Documentation

- **Implementation Plan:** `docs/desktop-expansion-plan/IMPLEMENTATION_PLAN.md`
- **Architecture:** `docs/desktop-expansion-plan/SMART_SYNC_ARCHITECTURE.md`
- **Overview:** `docs/desktop-expansion-plan/README.md`

---

**Last Updated:** 2026-12-02 02:09 UTC

**Next Review:** When starting new session (always read STATUS.md first)
