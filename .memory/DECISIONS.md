# Architecture Decisions Log

**Purpose:** Record key decisions, rationale, and alternatives considered

**Last Updated:** 2026-12-02 02:09 UTC

---

## Decision 1: Use Shared Kotlin JVM Engine (Not Mare Fork)

**Date:** 2026-12-02  
**Status:** ✅ Accepted  
**Decider:** Project Team

### Context
Need to expand YL-Private-Agents from Android-only to cross-platform (Android + Desktop) with smart bidirectional sync.

### Options Considered

#### Option A: Fork mare (Rust + Lua)
- **Pros:**
  - ✅ Complete TUI, ACP, RPC already implemented
  - ✅ Lua plugin system (hot-reload)
  - ✅ OS sandboxing
- **Cons:**
  - ❌ Two different engines (Android Kotlin ≠ Desktop Rust/Lua)
  - ❌ NOT "same brain" (engines will diverge)
  - ❌ Complex sync bridge (Kotlin ↔ Rust FFI)
  - ❌ Room (Android) ↔ JSONL (Desktop) conversion

#### Option B: Port Android to Rust
- **Pros:**
  - ✅ Single Rust codebase
  - ✅ Fast performance
- **Cons:**
  - ❌ 10-15 days porting effort
  - ❌ Loses Android ecosystem (Room, Compose, etc.)
  - ❌ Would need to rewrite Android UI in Rust

#### Option C: Shared Kotlin JVM Engine ✅ CHOSEN
- **Pros:**
  - ✅ TRUE "same brain" (identical agent logic on Android & Desktop)
  - ✅ Minimal porting (agent logic already in Kotlin)
  - ✅ Environment-aware (Platform abstraction)
  - ✅ Clean sync (pure Kotlin CRDTs, no FFI)
  - ✅ Android stays intact (just refactor to use `:engine-core`)
- **Cons:**
  - ⚠️ Desktop needs JVM (~150 MB)
  - ⚠️ No mare (we build our own TUI with Lanterna)
  - ⚠️ 3 weeks implementation time

### Decision
**Chosen: Option C (Shared Kotlin JVM Engine)**

### Rationale
1. **Same brain requirement:** Only Option C gives identical agent logic on both platforms
2. **Smart sync requirement:** Pure Kotlin CRDTs are simpler than Kotlin ↔ Rust bridge
3. **Time to market:** 3 weeks vs 10-15 days (porting to Rust)
4. **Maintenance:** One codebase vs two engines to maintain

### Consequences
- ✅ Desktop needs JVM (acceptable tradeoff)
- ✅ Must build TUI ourselves (use Lanterna, proven library)
- ✅ Android `:app` must be refactored to use `:engine-core`
- ✅ 3-week implementation timeline

### References
- Research: `docs/desktop-expansion-plan/MARE_REVIEW_REPORT.md`
- Architecture: `docs/desktop-expansion-plan/SMART_SYNC_ARCHITECTURE.md`

---

## Decision 2: Use CRDTs + Vector Clocks for Sync

**Date:** 2026-12-02  
**Status:** ✅ Accepted  
**Decider:** Project Team

### Context
Need smart bidirectional sync between Android and Desktop with offline capability and conflict resolution.

### Options Considered

#### Option A: Last-Write-Wins (LWW) Only
- **Pros:**
  - ✅ Simple to implement
  - ✅ No conflict UI needed
- **Cons:**
  - ❌ Loses data (overwrites loser)
  - ❌ No ordering guarantees

#### Option B: Operational Transformation (OT)
- **Pros:**
  - ✅ Fine-grained merging (character-level)
- **Cons:**
  - ❌ Complex to implement
  - ❌ Requires centralized server for conflict resolution

#### Option C: CRDTs + Vector Clocks ✅ CHOSEN
- **Pros:**
  - ✅ Conflict-free (mathematical guarantees)
  - ✅ Offline-first (no central server needed)
  - ✅ Eventual consistency
  - ✅ Vector clocks for ordering
- **Cons:**
  - ⚠️ More complex than LWW
  - ⚠️ Still need UI for concurrent edits (LWW tiebreaker)

### Decision
**Chosen: Option C (CRDTs + Vector Clocks + LWW Tiebreaker)**

### Rationale
1. **Offline requirement:** CRDTs work without central server
2. **Bidirectional requirement:** Either device can initiate sync
3. **Smart merge requirement:** Vector clocks detect conflicts, 3-way merge resolves

### Implementation Strategy
```kotlin
// Vector Clock
Map<String, Long> vectorClock
  "android-1" → 10
  "desktop-1" → 8

// CRDT: LWW-Element-Set
fun merge(local: Record, remote: Record): Record {
    return when (compareVectorClocks(local.clock, remote.clock)) {
        BEFORE → remote       // Remote is newer
        AFTER → local         // Local is newer
        CONCURRENT → {        // Conflict! Use timestamp
            if (remote.timestamp > local.timestamp) remote else local
        }
    }
}
```

### Consequences
- ✅ Each device tracks vector clock (per-device logical clock)
- ✅ Each record carries vector clock + timestamp
- ✅ Sync compares vector clocks to detect conflicts
- ✅ LWW resolves concurrent edits (prompt user if ambiguous)

### References
- Architecture: `docs/desktop-expansion-plan/SMART_SYNC_ARCHITECTURE.md`
- CRDTs: https://crdt.tech/
- Vector Clocks: https://en.wikipedia.org/wiki/Vector_clock

---

## Decision 3: Use Lanterna for Desktop TUI (Not Kotlin/Native)

**Date:** 2026-12-02  
**Status:** ✅ Accepted  
**Decider:** Project Team

### Context
Need Desktop CLI/TUI that uses `:engine-core` (Kotlin JVM).

### Options Considered

#### Option A: Kotlin/Native + termion/crossterm
- **Pros:**
  - ✅ Native binary (no JVM)
  - ✅ Small binary size
- **Cons:**
  - ❌ Can't use `:engine-core` (JVM, not Native)
  - ❌ Would need to port agent to Kotlin/Native
  - ❌ Kotlin/Native toolchain is immature

#### Option B: Java Swing GUI
- **Pros:**
  - ✅ Works with Kotlin JVM
  - ✅ Rich UI
- **Cons:**
  - ❌ GUI, not TUI (not terminal-based)
  - ❌ Heavy dependencies

#### Option C: Lanterna TUI ✅ CHOSEN
- **Pros:**
  - ✅ Works with Kotlin JVM (pure Java library)
  - ✅ Terminal-based (matches CLI requirement)
  - ✅ Proven (used in production apps)
  - ✅ Cross-platform (Windows, Linux, macOS)
- **Cons:**
  - ⚠️ Not as polished as mare's ratatui TUI
  - ⚠️ Java-style API (not Kotlin-idiomatic)

### Decision
**Chosen: Option C (Lanterna TUI)**

### Rationale
1. **Kotlin JVM requirement:** Lanterna is pure Java, works with `:engine-core`
2. **TUI requirement:** Terminal-based, not GUI
3. **Cross-platform requirement:** Works on Windows, Linux, macOS
4. **Proven:** Used in production (e.g., Minecraft server admin tools)

### Implementation
```kotlin
// Lanterna TUI
dependencies {
    implementation("com.googlecode.lanterna:lanterna:3.1.1")
}

// Basic usage
val terminal = DefaultTerminalFactory().createTerminal()
val screen = TerminalScreen(terminal)
screen.startScreen()
// Draw UI...
```

### Consequences
- ✅ Desktop TUI works with Kotlin JVM
- ✅ No porting needed (pure JVM library)
- ⚠️ UI may not be as polished as mare (acceptable tradeoff)

### References
- Lanterna: https://github.com/mabe02/lanterna
- Plan: `docs/desktop-expansion-plan/IMPLEMENTATION_PLAN.md` Phase 2

---

## Decision 4: Use WebSocket + File Sync (Not Pure WebSocket)

**Date:** 2026-12-02  
**Status:** ✅ Accepted  
**Decider:** Project Team

### Context
Need sync transport between Android and Desktop.

### Options Considered

#### Option A: WebSocket Only
- **Pros:**
  - ✅ Real-time sync
  - ✅ Bidirectional
- **Cons:**
  - ❌ Requires both devices online simultaneously
  - ❌ Requires direct network connection (NAT issues)

#### Option B: File Sync Only (Syncthing/Dropbox)
- **Pros:**
  - ✅ Offline-capable
  - ✅ Works across networks
- **Cons:**
  - ❌ Not real-time (delay)
  - ❌ Requires file sync service

#### Option C: WebSocket + File Sync ✅ CHOSEN
- **Pros:**
  - ✅ Real-time when both online (WebSocket)
  - ✅ Offline-capable (File sync)
  - ✅ User choice (configure transport)
- **Cons:**
  - ⚠️ More complex (two transports)

### Decision
**Chosen: Option C (WebSocket + File Sync)**

### Rationale
1. **Online scenario:** WebSocket gives real-time sync (best UX)
2. **Offline scenario:** File sync via Syncthing/Dropbox (resilient)
3. **Flexibility:** User chooses based on their setup

### Implementation
```kotlin
// WebSocket Sync (online)
class WebSocketSync(val deviceId: String, val url: String) {
    suspend fun connect() { /* Ktor WebSocket */ }
    suspend fun sendDiff(diff: SyncDiff) { /* ... */ }
}

// File Sync (offline)
class FileSync(val syncDir: File) {
    suspend fun exportSessions() { /* Write JSONL */ }
    suspend fun importSessions() { /* Read JSONL + CRDT merge */ }
}

// Coordinator picks transport
class SyncCoordinator {
    suspend fun sync() {
        if (isOnline && canConnectToRemote) {
            webSocketSync.connect()
        } else {
            fileSync.exportSessions()
        }
    }
}
```

### Consequences
- ✅ Best UX when online (real-time WebSocket)
- ✅ Works offline (File sync)
- ✅ User configures which to use
- ⚠️ Two code paths to maintain (acceptable)

### References
- Architecture: `docs/desktop-expansion-plan/SMART_SYNC_ARCHITECTURE.md`
- Ktor WebSocket: https://ktor.io/docs/websocket.html

---

## Decision 5: Use JDBC SQLite (Not Exposed or Room-on-Desktop)

**Date:** 2026-12-02  
**Status:** ✅ Accepted  
**Decider:** Project Team

### Context
Desktop needs database that shares schema with Android Room.

### Options Considered

#### Option A: Room on Desktop
- **Pros:**
  - ✅ Same ORM as Android
  - ✅ Automatic schema parity
- **Cons:**
  - ❌ Room requires Android runtime (not pure JVM)
  - ❌ Not officially supported on desktop

#### Option B: Exposed (Kotlin SQL DSL)
- **Pros:**
  - ✅ Kotlin-idiomatic DSL
  - ✅ Type-safe queries
- **Cons:**
  - ❌ Different API than Room (duplication)
  - ❌ Adds another abstraction layer

#### Option C: JDBC SQLite ✅ CHOSEN
- **Pros:**
  - ✅ Pure JVM (works on desktop)
  - ✅ Direct SQL (matches Room schema DDL)
  - ✅ Minimal dependencies
- **Cons:**
  - ⚠️ Manual SQL (no ORM)
  - ⚠️ No type-safe queries (acceptable)

### Decision
**Chosen: Option C (JDBC SQLite)**

### Rationale
1. **Pure JVM:** Works on desktop without Android runtime
2. **Schema parity:** Use same DDL as Room (copy from Android)
3. **Simplicity:** No ORM layer, direct SQL

### Implementation
```kotlin
// JDBC SQLite
class DesktopDatabase(val path: File) {
    private val connection: Connection = DriverManager.getConnection("jdbc:sqlite:$path")
    
    fun saveSessions(sessions: List<SessionRecord>) {
        val sql = "INSERT INTO sessions (id, workspace_id, name, created_at, ...) VALUES (?, ?, ?, ?)"
        connection.prepareStatement(sql).use { stmt ->
            sessions.forEach { session ->
                stmt.setString(1, session.id)
                stmt.setString(2, session.workspaceId)
                // ...
                stmt.executeUpdate()
            }
        }
    }
}
```

### Consequences
- ✅ Desktop DB is pure JVM
- ✅ Schema parity with Room (same DDL)
- ⚠️ Manual SQL queries (no ORM)
- ✅ Mappers bridge Records ↔ JDBC (like Room mappers)

### References
- Plan: `docs/desktop-expansion-plan/IMPLEMENTATION_PLAN.md` Phase 2
- JDBC SQLite: https://github.com/xerial/sqlite-jdbc

---

## Decision Summary Table

| # | Decision | Date | Status | Rationale |
|---|----------|------|--------|-----------|
| 1 | Shared Kotlin JVM Engine | 2026-12-02 | ❌ SUPERSEDED | Replaced by Decision 6 |
| 2 | CRDTs + Vector Clocks | 2026-12-02 | ✅ Accepted | Offline-first, conflict-free |
| 3 | Lanterna TUI | 2026-12-02 | ❌ SUPERSEDED | Replaced by mare TUI (ratatui) |
| 4 | WebSocket + File Sync | 2026-12-02 | ✅ Accepted | Real-time + offline |
| 5 | JDBC SQLite | 2026-12-02 | ❌ SUPERSEDED | Replaced by mare JSONL + ACP |
| 6 | Fork mare (Rust + Lua) for Desktop | 2026-12-02 | ✅ Accepted | Faster, complete ACP/TUI/RPC, "same brain" via ACP sync |

---

### Decision 6: Fork mare (Rust + Lua) for Desktop Agent

**Date:** 2026-12-02  
**Status:** ✅ Accepted  
**Decider:** Project Team (user request)

### Context
User requested using mare's Rust codebase instead of Kotlin JVM for the desktop agent. mare is a complete, production-ready agent harness with TUI, ACP, RPC, Lua plugins, and OS sandboxing already implemented.

### Options Considered

#### Option A: Shared Kotlin JVM Engine (Previous Decision 1)
- **Pros:** TRUE same brain (identical Kotlin code)
- **Cons:** 3 weeks implementation, need to build TUI from scratch, no existing ACP/TUI/RPC
- **Status:** ❌ SUPERSEDED by Decision 6

#### Option B: Fork mare (Rust + Lua) ✅ CHOSEN
- **Pros:**
  - ✅ Complete TUI (ratatui), ACP, RPC already implemented
  - ✅ Lua plugin system (hot-reloadable)
  - ✅ OS sandboxing (bubblewrap/Landlock/Seatbelt)
  - ✅ 250 commits, production-tested
  - ✅ ~1-2 weeks to fork + customize vs 3 weeks for Kotlin JVM
  - ✅ ACP client built-in (`mare acp`)
- **Cons:**
  - ⚠️ Two different languages (Android Kotlin JVM ≠ Desktop Rust/Lua)
  - ⚠️ "Same brain" achieved via ACP sync protocol, not shared code
  - ⚠️ Room (Android) ↔ JSONL (mare) conversion needed
  - ⚠️ Kotlin ↔ Rust FFI not needed (ACP over WebSocket instead)

### Decision
**Chosen: Option B (Fork mare + Android ACP Server)**

### Rationale
1. **Faster time to market:** mare is 90% complete (TUI, ACP, RPC, sessions, sandboxing)
2. **ACP is the "same brain":** Android exposes ACP server, mare connects as ACP client — both speak the same protocol
3. **Less porting:** No need to port Android AgentEngine to Rust/Lua; Android stays as-is
4. **mare is powerful:** Can be customized via Lua plugins for YL-specific tools
5. **User preference:** User explicitly requested using mare code

### Implementation Strategy
```
Android (:app, Kotlin JVM)          Desktop (mare fork, Rust + Lua)
   ↓                                     ↓
ACP Server (WebSocket:8765)      ACP Client (mare acp)
Room DB (v27, SQLite)              mare JSONL sessions
Android tools (phone, reminders)   mare tools (read_file, bash, etc.)
                                   → forwarded to Android via ACP
```

**Same brain achieved through:**
- ACP protocol (both speak JSON-RPC 2.0 over WebSocket)
- Shared session data (synced via CRDTs + vector clocks)
- Same LLM providers (both connect to OpenAI/Anthropic/Gemini)
- Android tools exposed via ACP → mare can call them

### Consequences
- ✅ Desktop gets complete TUI, ACP, RPC immediately
- ✅ Android stays unchanged (no refactoring needed)
- ✅ Faster implementation (~1-2 weeks vs 3 weeks)
- ⚠️ Two codebases (Kotlin JVM + Rust/Lua) to maintain
- ⚠️ "Same brain" via protocol sync, not shared code
- ⚠️ Room ↔ JSONL conversion needed for session sync

### References
- mare repo: https://github.com/signalridge/mare
- mare ACP docs: docs/en/integrate/acp.md
- mare review: `docs/desktop-expansion-plan/MARE_REVIEW_REPORT.md`
- Sync architecture: `docs/desktop-expansion-plan/SMART_SYNC_ARCHITECTURE.md`

---

## Decision Summary Table

| # | Decision | Date | Status | Rationale |
|---|----------|------|--------|-----------|
| 1 | Shared Kotlin JVM Engine | 2026-12-02 | ❌ SUPERSEDED | Replaced by Decision 6 |
| 2 | CRDTs + Vector Clocks | 2026-12-02 | ✅ Accepted | Offline-first, conflict-free |
| 3 | Lanterna TUI | 2026-12-02 | ❌ SUPERSEDED | Replaced by mare TUI (ratatui) |
| 4 | WebSocket + File Sync | 2026-12-02 | ✅ Accepted | Real-time + offline |
| 5 | JDBC SQLite | 2026-12-02 | ❌ SUPERSEDED | Replaced by mare JSONL + ACP |
| 6 | Fork mare (Rust + Lua) for Desktop | 2026-12-02 | ✅ Accepted | Faster, complete ACP/TUI/RPC, "same brain" via ACP sync |

---

**END OF DECISIONS LOG**

**Next Decision:** TBD (will be recorded as implementation progresses)
