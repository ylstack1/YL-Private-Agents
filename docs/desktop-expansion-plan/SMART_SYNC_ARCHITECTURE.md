# Smart Sync Architecture: Android ↔ Desktop
**Goal:** One brain, two devices, smart bidirectional sync, no conflicts

---

## 🎯 Requirements Analysis

### Core Requirements
1. ✅ **Equal peers** — Android and Desktop are both full agents (not client/server)
2. ✅ **Same brain** — Shared agent logic, tools, providers (Claude, ChatGPT, Gemini)
3. ✅ **Environment-aware** — Android tools on Android, desktop tools on desktop
4. ✅ **Smart sync** — Git-like merge, conflict resolution, offline-capable
5. ✅ **Workspace sync** — Projects, sessions, history merge intelligently
6. ✅ **Bidirectional** — Android → Desktop or Desktop → Android (both directions)
7. ✅ **Standalone capable** — Works offline, syncs when connected

---

## 🏗️ Architecture Options

### Option A: Shared Kotlin JVM Engine + Platform Adapters (RECOMMENDED)

```
┌─────────────────────────────────────────────────────────────┐
│                 Shared Kotlin JVM Engine                    │
│  (:engine-core — agent loop, tools, providers, sync)       │
└─────────────────────────────────────────────────────────────┘
              ↓                              ↓
    ┌──────────────────┐          ┌──────────────────┐
    │   Android App    │          │  Desktop CLI/TUI │
    │  (:app module)   │          │  (:desktop-jvm)  │
    │                  │          │                  │
    │  - Room DB       │          │  - JDBC SQLite   │
    │  - Android UI    │          │  - Terminal UI   │
    │  - Android tools │          │  - Desktop tools │
    │  - Keystore      │          │  - Credential Mgr│
    └──────────────────┘          └──────────────────┘
              ↓                              ↓
    ┌──────────────────────────────────────────────────────────┐
    │          Sync Layer (CRDTs + Vector Clocks)             │
    │  - WebSocket (when online)                              │
    │  - Syncthing / Dropbox / iCloud (file-based)           │
    │  - Git-like merge (3-way merge for conflicts)          │
    └──────────────────────────────────────────────────────────┘
```

**Pros:**
- ✅ **Same Kotlin codebase** — Android `:app` and Desktop `:desktop-jvm` share `:engine-core`
- ✅ **Environment-aware** — Platform adapters (Room vs JDBC, Android Keystore vs Windows Credential Manager)
- ✅ **Fast sync** — WebSocket when online, file-based when offline
- ✅ **Smart merge** — CRDTs (Conflict-free Replicated Data Types) + vector clocks
- ✅ **Standalone** — Both devices work offline, sync later

**Cons:**
- ⚠️ Desktop needs JVM (but Kotlin/JVM is cross-platform)
- ⚠️ No mare (we build our own TUI using Kotlin/JLine3 or Lanterna)

---

### Option B: mare (Rust/Lua) + Android Bridge + Sync Service

```
┌───────────────────┐          ┌───────────────────┐
│   Android App     │          │   mare CLI/TUI    │
│  (Kotlin JVM)     │          │   (Rust + Lua)    │
│                   │          │                   │
│  - Android Agent  │          │  - mare Agent     │
│  - Room DB        │          │  - JSONL Sessions │
│  - Android tools  │          │  - Desktop tools  │
└───────────────────┘          └───────────────────┘
         ↓                               ↓
┌─────────────────────────────────────────────────────┐
│          Sync Bridge (Kotlin + Rust FFI)           │
│  - Bidirectional data translation                  │
│  - Room ↔ JSONL conversion                         │
│  - CRDT merge logic                                │
└─────────────────────────────────────────────────────┘
         ↓
┌─────────────────────────────────────────────────────┐
│          Sync Transport                             │
│  - WebSocket (when online)                          │
│  - Syncthing / Dropbox (when offline)              │
└─────────────────────────────────────────────────────┘
```

**Pros:**
- ✅ **Reuses mare** — TUI, ACP, sandboxing, Lua plugins
- ✅ **Android stays intact** — No major rewrite

**Cons:**
- ❌ **Two different engines** — Android (Kotlin) vs mare (Rust/Lua) → hard to keep "same brain"
- ❌ **Complex sync bridge** — Room ↔ JSONL, Kotlin ↔ Rust FFI
- ❌ **Divergence risk** — Android and Desktop agents drift over time

**Verdict:** This is fragile because Android and Desktop have different agent implementations.

---

### Option C: Kotlin JVM Everywhere + Sync Layer (BEST FOR "SAME BRAIN")

```
┌─────────────────────────────────────────────────────────────┐
│          Shared Kotlin JVM Engine (:engine-core)            │
│  - AgentEngine.kt (agent loop)                              │
│  - ToolRegistry.kt (file ops, shell, Android-specific)      │
│  - ProviderRegistry.kt (OpenAI, Anthropic, Gemini)         │
│  - ConversationManager.kt (turns, messages, compaction)     │
│  - SyncEngine.kt (CRDTs, vector clocks, 3-way merge)       │
└─────────────────────────────────────────────────────────────┘
              ↓                                    ↓
    ┌──────────────────────┐          ┌────────────────────────┐
    │   Android (:app)     │          │  Desktop (:desktop-jvm)│
    │                      │          │                        │
    │  UI: Compose         │          │  UI: TUI (Lanterna)    │
    │  DB: Room SQLite     │          │  DB: JDBC SQLite       │
    │  Secrets: Keystore   │          │  Secrets: Credential Mgr│
    │  Tools: Phone control│          │  Tools: Desktop shell  │
    └──────────────────────┘          └────────────────────────┘
              ↓                                    ↓
    ┌─────────────────────────────────────────────────────────┐
    │          Sync Layer (Kotlin Multiplatform)              │
    │  - CRDTs: LWW-Element-Set (Last-Write-Wins)            │
    │  - Vector Clocks: Track device order                    │
    │  - 3-Way Merge: Detect conflicts, merge intelligently   │
    │  - Transport: WebSocket (online) + File (offline)       │
    └─────────────────────────────────────────────────────────┘
```

**Pros:**
- ✅ **TRUE "same brain"** — Android and Desktop run **identical** Kotlin JVM engine
- ✅ **Environment-aware** — Platform adapters (Room/JDBC, Keystore/Credential Manager, Compose/TUI)
- ✅ **Smart sync** — CRDTs + vector clocks + 3-way merge
- ✅ **Offline-first** — Both work standalone, sync later
- ✅ **No divergence** — Agent logic is shared Kotlin module

**Cons:**
- ⚠️ Desktop needs JVM (~150 MB)
- ⚠️ No mare (we build our own TUI)
- ⚠️ 2-3 weeks implementation time (porting Android to shared module + sync layer)

**Verdict:** This is the **ONLY** option that truly gives "same brain" on both devices.

---

## 🧠 Sync Architecture Details

### 1. Database Schema (Shared)

**Canonical Schema (`:engine-core`):**
```kotlin
// Same schema on Android (Room) and Desktop (JDBC SQLite)
data class SessionRecord(
    val id: String,
    val workspaceId: String,
    val createdAt: Long,
    val lastModifiedAt: Long,
    val vectorClock: Map<String, Long>, // Per-device logical clock
    val tombstone: Boolean = false       // Soft-delete marker
)

data class MessageRecord(
    val id: String,
    val sessionId: String,
    val role: String,
    val content: String,
    val timestamp: Long,
    val deviceId: String,                // Which device created this
    val vectorClock: Map<String, Long>
)
```

**Platform Adapters:**
- **Android:** Room entities (`:app/data/db/`)
- **Desktop:** JDBC entities (`:desktop-jvm/data/db/`)
- **Bridge:** `EngineRecordMappers.kt` (already exists in your Android app)

---

### 2. CRDT (Conflict-free Replicated Data Types)

**Strategy: LWW-Element-Set (Last-Write-Wins)**

```kotlin
// In :engine-core/sync/CrdtEngine.kt
class CrdtEngine(val deviceId: String) {
    private val vectorClock = mutableMapOf<String, Long>()
    
    fun merge(local: SessionRecord, remote: SessionRecord): SessionRecord {
        // Compare vector clocks
        return when (compareVectorClocks(local.vectorClock, remote.vectorClock)) {
            VectorClockOrder.BEFORE -> remote  // Remote is newer
            VectorClockOrder.AFTER -> local    // Local is newer
            VectorClockOrder.CONCURRENT -> {
                // Conflict! Use timestamp as tiebreaker (LWW)
                if (remote.lastModifiedAt > local.lastModifiedAt) remote else local
            }
            VectorClockOrder.EQUAL -> local
        }
    }
    
    fun incrementClock() {
        vectorClock[deviceId] = (vectorClock[deviceId] ?: 0) + 1
    }
}
```

**How it works:**
1. Each device has a unique `deviceId` (Android: "android-device-1", Desktop: "desktop-device-1")
2. Every write increments that device's vector clock
3. Sync compares vector clocks to detect conflicts
4. Last-Write-Wins (LWW) resolves conflicts using timestamps

---

### 3. Sync Transports

#### **A. WebSocket (Online, Real-Time)**

```kotlin
// In :engine-core/sync/WebSocketSync.kt
class WebSocketSync(val deviceId: String, val remoteUrl: String) {
    fun connect() {
        // Connect to ws://other-device-ip:8765
        // Send incremental diffs
        // Receive incremental diffs
    }
    
    fun sendDiff(diff: SyncDiff) {
        // Send only changed records since last sync
    }
    
    fun receiveDiff(diff: SyncDiff) {
        // Apply remote diff using CRDT merge
    }
}
```

**When to use:** Android and Desktop on same WiFi

**Flow:**
1. Device A connects to Device B (either direction)
2. Exchange vector clocks
3. Send incremental diffs (only changed records)
4. Apply CRDT merge
5. Acknowledge sync

---

#### **B. File-Based Sync (Offline, via Syncthing/Dropbox/iCloud)**

```kotlin
// In :engine-core/sync/FileSync.kt
class FileSync(val syncDir: File) {
    fun exportSessions() {
        // Export SQLite → JSONL files
        // Write to ~/yl-agent-sync/ (Syncthing folder)
    }
    
    fun importSessions() {
        // Read JSONL files from ~/yl-agent-sync/
        // Apply CRDT merge
        // Update local SQLite
    }
    
    fun detectConflicts(): List<ConflictRecord> {
        // Compare local vs. remote vector clocks
        // Return conflicted records
    }
}
```

**When to use:** Offline or no direct network connection

**Flow:**
1. Device A exports sessions to `~/yl-agent-sync/sessions.jsonl`
2. Syncthing/Dropbox syncs file to Device B
3. Device B imports, detects conflicts, applies CRDT merge
4. Device B exports merged result
5. Syncthing syncs back to Device A

---

### 4. Conflict Resolution UI

```kotlin
// Desktop TUI (Lanterna) or Android Compose
fun showConflictDialog(conflict: ConflictRecord) {
    println("Conflict detected in session ${conflict.sessionId}:")
    println("  Local:  ${conflict.local.lastModifiedAt} (${conflict.local.deviceId})")
    println("  Remote: ${conflict.remote.lastModifiedAt} (${conflict.remote.deviceId})")
    println("Choose: [1] Keep Local  [2] Keep Remote  [3] Merge")
    
    val choice = readLine()
    when (choice) {
        "1" -> applyLocal(conflict)
        "2" -> applyRemote(conflict)
        "3" -> merge3Way(conflict)
    }
}
```

**Auto-resolve when possible:**
- Same `vectorClock` → no conflict (already synced)
- One `vectorClock` is strictly greater → keep that one
- Concurrent writes → use Last-Write-Wins (LWW) or prompt user

---

### 5. Environment-Aware Tools

```kotlin
// In :engine-core/tools/ToolRegistry.kt
class ToolRegistry(val platform: Platform) {
    fun registerTools() {
        // Common tools (all platforms)
        register(ReadFileTool())
        register(WriteFileTool())
        register(BashTool())
        register(GitTool())
        
        // Android-specific tools
        if (platform == Platform.ANDROID) {
            register(PhoneControlTool())
            register(ReminderTool())
            register(ContactsTool())
        }
        
        // Desktop-specific tools
        if (platform == Platform.DESKTOP) {
            register(DesktopShellTool())
            register(ClipboardTool())
            register(NotificationTool())
        }
    }
}

enum class Platform { ANDROID, DESKTOP }
```

**Android tools** (only on Android):
- `phone_control` — UI automation
- `android_reminder` — Calendar/reminders
- `android_contacts` — Contact lookup

**Desktop tools** (only on Desktop):
- `desktop_shell` — Native shell (PowerShell, bash)
- `clipboard` — System clipboard
- `notification` — Desktop notifications

**Shared tools** (both platforms):
- `read_file`, `write_file`, `edit_file` — File operations
- `bash` / `shell` — Shell commands (via Termux on Android, native on Desktop)
- `git_*` — Git operations
- `web_fetch`, `web_search` — Web access

---

## 🔄 Sync Scenarios

### Scenario 1: Android → Desktop (Real-Time)

```
1. User on Android creates new session
2. Android increments vectorClock["android-1"] = 5
3. Android connects to Desktop via WebSocket (ws://desktop-ip:8765)
4. Android sends SyncDiff { sessions: [new session], vectorClock: {"android-1": 5} }
5. Desktop receives, compares vectorClocks
6. Desktop applies CRDT merge (new session, no conflict)
7. Desktop saves to JDBC SQLite
8. Desktop sends ACK
9. Android marks session as synced
```

---

### Scenario 2: Offline Edit + Sync Later

```
1. User on Android (offline) edits session A at timestamp 1000
   - Android vectorClock: {"android-1": 10}
2. User on Desktop (offline) edits session A at timestamp 1200
   - Desktop vectorClock: {"desktop-1": 8}
3. Android connects to Desktop (or via Syncthing)
4. Both devices exchange vectorClocks
5. Conflict detected: concurrent writes (neither clock dominates)
6. LWW: timestamp 1200 > 1000 → Desktop version wins
7. Desktop's version is applied to both devices
8. Android updates vectorClock: {"android-1": 10, "desktop-1": 8}
```

---

### Scenario 3: Bidirectional (Android ↔ Desktop)

```
1. Android creates session X
2. Desktop creates session Y
3. Both connect via WebSocket
4. Exchange diffs:
   - Android sends session X
   - Desktop sends session Y
5. Both apply CRDT merge (no conflict, disjoint writes)
6. Both now have sessions X and Y
7. VectorClocks updated: {"android-1": 5, "desktop-1": 3}
```

---

### Scenario 4: 3-Way Merge (Smart Conflict Resolution)

```
1. Base: session A with 3 messages (M1, M2, M3)
2. Android adds M4 (offline)
3. Desktop adds M5 (offline)
4. Sync:
   - Base: [M1, M2, M3]
   - Android: [M1, M2, M3, M4]
   - Desktop: [M1, M2, M3, M5]
   - Merged: [M1, M2, M3, M4, M5]  ← 3-way merge (append both)
```

---

## 🛠️ Implementation Plan

### Phase 1: Shared Kotlin JVM Engine (1 week)

**Goal:** Port Android `:app` agent logic to shared `:engine-core` module

```
:engine-core/          ← NEW shared Kotlin JVM module
  ├─ agent/
  │  ├─ AgentEngine.kt         ← Port from :app/agent/AgentEngine.kt
  │  ├─ ConversationManager.kt ← Port from :app
  │  └─ ...
  ├─ tools/
  │  ├─ ToolRegistry.kt        ← Port from :app/tools/
  │  ├─ ReadFileTool.kt
  │  ├─ PhoneControlTool.kt    ← Android-specific (guarded by Platform.ANDROID)
  │  └─ ...
  ├─ llm/
  │  ├─ ProviderRegistry.kt    ← Port from :app/llm/
  │  └─ ...
  ├─ sync/
  │  ├─ CrdtEngine.kt          ← NEW (CRDTs + vector clocks)
  │  ├─ WebSocketSync.kt       ← NEW (real-time sync)
  │  ├─ FileSync.kt            ← NEW (offline sync)
  │  └─ ConflictResolver.kt    ← NEW (3-way merge)
  └─ data/
     ├─ SessionRecord.kt       ← Canonical schema
     ├─ MessageRecord.kt
     └─ ...
```

**Work:**
1. Create `:engine-core` module (Kotlin JVM)
2. Move `AgentEngine.kt`, `ToolRegistry.kt`, `ProviderRegistry.kt`, etc. from `:app` to `:engine-core`
3. Add `Platform` enum (ANDROID, DESKTOP) for environment-aware tools
4. `:app` depends on `:engine-core`

---

### Phase 2: Desktop Kotlin JVM Module (1 week)

**Goal:** Create `:desktop-jvm` module with TUI using Lanterna

```
:desktop-jvm/          ← NEW Kotlin JVM module
  ├─ Main.kt           ← Entry point (Lanterna TUI)
  ├─ DesktopPlatform.kt ← Platform adapter (JDBC, Windows Credential Manager)
  ├─ DesktopDatabase.kt ← JDBC SQLite (same schema as Room)
  ├─ DesktopSecretStore.kt ← Windows Credential Manager / Linux Secret Service
  └─ tui/
     ├─ TuiScreen.kt   ← Lanterna TUI (session list, chat, composer)
     └─ ...
```

**Libraries:**
- **TUI:** [Lanterna](https://github.com/mabe02/lanterna) (pure Java TUI, works on JVM)
- **CLI args:** [Clikt](https://github.com/ajalt/clikt) (Kotlin CLI parser)
- **Database:** JDBC SQLite
- **Secrets:** JNA (Java Native Access) for Windows Credential Manager / Linux Secret Service

**Work:**
1. Create `:desktop-jvm` module
2. Add Lanterna TUI (session list, chat area, composer)
3. Wire `:engine-core` agent to TUI
4. Add JDBC SQLite persistence

---

### Phase 3: Sync Layer (1 week)

**Goal:** Add CRDTs, vector clocks, WebSocket sync, file sync

```
:engine-core/sync/
  ├─ CrdtEngine.kt         ← CRDT merge logic
  ├─ VectorClock.kt        ← Per-device logical clock
  ├─ WebSocketSync.kt      ← Real-time sync (Ktor WebSocket)
  ├─ FileSync.kt           ← Offline sync (JSONL import/export)
  ├─ ConflictResolver.kt   ← 3-way merge + LWW
  └─ SyncCoordinator.kt    ← Orchestrates sync (auto-detect transport)
```

**Libraries:**
- **WebSocket:** [Ktor](https://ktor.io/) (Kotlin async HTTP + WebSocket)
- **File sync:** Kotlin `java.io.File` (JSONL export/import)
- **Vector clocks:** Pure Kotlin (no library needed)

**Work:**
1. Implement CRDT merge logic (LWW-Element-Set)
2. Add vector clocks (per-device logical clock)
3. WebSocket sync (Android → Desktop or Desktop → Android)
4. File sync (JSONL export/import for Syncthing/Dropbox)
5. Conflict resolution UI (prompt user when LWW is ambiguous)

---

### Phase 4: Integration & Testing (3-4 days)

**Work:**
1. Wire sync layer to Android `:app` (Room → FileSync / WebSocketSync)
2. Wire sync layer to Desktop `:desktop-jvm` (JDBC → FileSync / WebSocketSync)
3. Test scenarios:
   - Android → Desktop (real-time WebSocket)
   - Desktop → Android (real-time WebSocket)
   - Offline edits + sync later (file-based)
   - Conflict resolution (3-way merge)
4. Add sync UI:
   - Android: Compose dialog for conflicts
   - Desktop: Lanterna TUI dialog for conflicts

---

## 📊 Comparison: Option A vs. Option C

| Aspect | Option A (Android + mare) | Option C (Shared Kotlin JVM) |
|--------|---------------------------|------------------------------|
| **Same brain** | ❌ No (Android Kotlin ≠ mare Rust/Lua) | ✅ Yes (same Kotlin codebase) |
| **Environment-aware** | ⚠️ Hard (two engines) | ✅ Easy (Platform enum) |
| **Smart sync** | ⚠️ Complex (Kotlin ↔ Rust bridge) | ✅ Clean (pure Kotlin) |
| **Offline-capable** | ⚠️ Needs bridge | ✅ Native |
| **Bidirectional** | ⚠️ Complex | ✅ Native |
| **TUI quality** | ✅ Excellent (mare ratatui) | ⚠️ Good (Lanterna, not as polished) |
| **Implementation time** | 1 week | 3 weeks |
| **Maintenance burden** | ❌ High (two engines) | ✅ Low (one engine) |

**Verdict:** Option C is the **ONLY** option that truly gives "same brain" on both devices.

---

## 🎯 Final Recommendation

### ✅ **RECOMMENDED: Option C (Shared Kotlin JVM Engine + Sync Layer)**

**Why:**
1. ✅ **TRUE "same brain"** — Android and Desktop run **identical** agent logic
2. ✅ **Environment-aware** — Platform adapters (Android tools on Android, desktop tools on desktop)
3. ✅ **Smart sync** — CRDTs + vector clocks + 3-way merge
4. ✅ **Offline-first** — Both work standalone, sync later
5. ✅ **Bidirectional** — Android ↔ Desktop (either initiates)
6. ✅ **No divergence** — Agent logic is shared Kotlin module

**Tradeoffs:**
- ⚠️ Desktop needs JVM (~150 MB)
- ⚠️ No mare (we build our own TUI with Lanterna)
- ⚠️ 3 weeks implementation time

**But:** This is the **ONLY** architecture that meets your requirement: "same brain, both Android and Desktop, smart sync, no conflicts."

---

## 🚀 Next Steps

1. ✅ Create `:engine-core` module (shared Kotlin JVM)
2. ✅ Port Android agent logic to `:engine-core`
3. ✅ Create `:desktop-jvm` module (Lanterna TUI)
4. ✅ Add sync layer (CRDTs, vector clocks, WebSocket, file sync)
5. ✅ Test end-to-end: Android ↔ Desktop sync

**Start with Phase 1 (shared Kotlin JVM engine)?**
