# Module Structure: After Desktop Expansion

**Project:** YL-Private-Agents  
**Branch:** `feat/kotlin-desktop-expansion-v2`  
**Base:** `rebrand/yl-private-agents`  
**Date:** 2026-12-02  
**Status:** Planned (Phase 1 will implement)

---

## 📦 Gradle Module Structure

```
YL-Private-Agents/
├─ :app                 ← Android application (existing, refactored)
│  └─ Depends on: :engine-core
├─ :engine-core         ← NEW: Shared Kotlin JVM agent brain
│  └─ Depends on: nothing (pure Kotlin JVM)
└─ :desktop-jvm         ← NEW: Desktop CLI/TUI application
   └─ Depends on: :engine-core
```

### Dependency Graph

```
:app (Android)  ───────────┐
                           ├──> :engine-core (Shared agent brain)
:desktop-jvm (Desktop) ────┘
```

`:engine-core` has **zero Android/Desktop dependencies** — pure Kotlin JVM only.

---

## 📁 `:engine-core` Module

**Type:** Kotlin JVM library  
**Package:** `com.ylprivate.engine`  
**Dependencies:** Kotlin stdlib, kotlinx-coroutines-core, kotlinx-serialization-json, OkHttp, Ktor (WebSocket)

```
engine-core/
├─ build.gradle.kts
├─ settings.gradle.kts (include)
├─ src/main/kotlin/com/ylprivate/engine/
│  ├─ agent/
│  │  ├─ AgentEngine.kt         ← Ported from :app/agent/AgentEngine.kt
│  │  ├─ ConversationManager.kt ← Ported from :app
│  │  ├─ ContextManager.kt      ← Ported from :app
│  │  ├─ PermissionMode.kt      ← Ported from :app
│  │  ├─ AgentMode.kt           ← Ported from :app
│  │  └─ ApprovalRequest.kt     ← Ported from :app
│  ├─ tools/
│  │  ├─ ToolRegistry.kt        ← Ported from :app/tools/ToolRegistry.kt
│  │  ├─ Tool.kt                ← Interface
│  │  ├─ ReadFileTool.kt        ← Portable file read
│  │  ├─ WriteFileTool.kt       ← Portable file write
│  │  ├─ EditFileTool.kt        ← Portable file edit
│  │  ├─ BashTool.kt            ← Portable shell execution
│  │  ├─ GitTool.kt             ← Portable git operations
│  │  ├─ WebFetchTool.kt        ← Portable web fetch
│  │  └─ (platform-specific tools guarded by Platform enum)
│  ├─ llm/
│  │  ├─ ProviderRegistry.kt    ← Ported from :app/llm/
│  │  ├─ Provider.kt            ← Interface
│  │  ├─ OpenAiProvider.kt      ← Portable
│  │  ├─ AnthropicProvider.kt   ← Portable
│  │  ├─ GeminiProvider.kt      ← Portable
│  │  └─ OpenAiCompatProvider.kt ← Portable (local models)
│  ├─ sync/
│  │  ├─ SyncEngine.kt          ← NEW (CRDTs + merge)
│  │  ├─ VectorClock.kt         ← NEW (per-device logical clock)
│  │  ├─ WebSocketSync.kt       ← NEW (Ktor WebSocket client)
│  │  ├─ FileSync.kt            ← NEW (JSONL export/import)
│  │  └─ ConflictResolver.kt    ← NEW (3-way merge + LWW)
│  ├─ data/
│  │  ├─ SessionRecord.kt       ← Canonical schema (Serializable)
│  │  ├─ MessageRecord.kt       ← Canonical schema (Serializable)
│  │  └─ ToolCallRecord.kt      ← Canonical schema (Serializable)
│  └─ platform/
│     ├─ Platform.kt            ← enum class { ANDROID, DESKTOP }
│     ├─ PlatformAdapter.kt     ← Interface (DB, secrets, shell)
│     └─ ...
└─ src/test/kotlin/com/ylprivate/engine/      ← Unit tests
```

### Platform-Specific Tool Guarding

```kotlin
// In ToolRegistry.registerAll():
when (platform.getPlatform()) {
    Platform.ANDROID -> {
        register(PhoneControlTool(platform))   // Android only
        register(ReminderTool(platform))       // Android only
        register(ContactsTool(platform))       // Android only
    }
    Platform.DESKTOP -> {
        register(ClipboardTool(platform))      // Desktop only
        register(NotificationTool(platform))   // Desktop only
        register(DesktopShellTool(platform))   // Desktop only
    }
}
// Core tools (all platforms):
register(ReadFileTool(platform))
register(WriteFileTool(platform))
register(BashTool(platform))
```

---

## 📁 `:app` Module (Refactored)

**Type:** Android application  
**Package:** `com.ylprivate.agents`  
**Depends on:** `:engine-core`

```
app/
├─ build.gradle.kts        ← implementation(project(":engine-core"))
├─ src/main/
│  ├─ java/com/ylprivate/agents/
│  │  ├─ ui/                        ← Compose UI (unchanged)
│  │  ├─ data/db/
│  │  │  ├─ AppDatabase.kt          ← Room (unchanged)
│  │  │  ├─ SessionEntity.kt        ← Maps to SessionRecord
│  │  │  ├─ MessageEntity.kt        ← Maps to MessageRecord
│  │  │  └─ EngineRecordMappers.kt  ← NEW: Room ↔ Engine bridge
│  │  ├─ platform/
│  │  │  ├─ AndroidPlatform.kt      ← NEW: Implements PlatformAdapter
│  │  │  ├─ AndroidSecretStore.kt   ← NEW: Android Keystore
│  │  │  └─ AndroidToolRegistry.kt  ← NEW: Registers Android-specific tools
│  │  └─ AgentService.kt            ← Wires :engine-core to Android
│  └─ res/
│     ├─ values/strings.xml   ← app_name = "YL Private Agents"
│     └── themes.xml          ← Theme.YLPrivateAgents
└─ src/test/              ← Existing 350 tests + BaselineTest
```

### AndroidPlatform Implementation

```kotlin
class AndroidPlatform(
    private val context: Context,
    private val database: AppDatabase
) : PlatformAdapter {
    
    override suspend fun saveSessions(sessions: List<SessionRecord>) {
        val entities = sessions.map { mapper.toSessionEntity(it) }
        database.sessionDao().insertAll(entities)
    }
    
    override suspend fun loadSessions(): List<SessionRecord> {
        val entities = database.sessionDao().getAll()
        return entities.map { mapper.toSessionRecord(it) }
    }
    
    override suspend fun saveSecret(key: String, value: String) {
        // Android Keystore
    }
    
    override suspend fun loadSecret(key: String): String? {
        // Android Keystore
    }
    
    override fun getPlatform(): Platform = Platform.ANDROID
    
    override fun getWorkingDirectory(): File = context.filesDir
}
```

---

## 📁 `:desktop-jvm` Module

**Type:** Kotlin JVM application  
**Package:** `com.ylprivate.desktop`  
**Depends on:** `:engine-core`  
**Libraries:** Lanterna (TUI), JDBC SQLite, Ktor (WebSocket), JNA (secrets), Clikt (CLI args)

```
desktop-jvm/
├─ build.gradle.kts
├─ src/main/kotlin/com/ylprivate/desktop/
│  ├─ Main.kt                    ← Entry point (Lanterna TUI)
│  ├─ ui/
│  │  ├─ TuiApp.kt               ← Lanterna TUI root
│  │  ├─ SessionListPanel.kt     ← Session sidebar
│  │  ├─ ChatPanel.kt            ← Chat area
│  │  └─ ComposerPanel.kt        ← Input composer
│  ├─ data/db/
│  │  ├─ DesktopDatabase.kt      ← JDBC SQLite
│  │  ├─ SessionRecord.kt        ← Maps to :engine-core SessionRecord
│  │  └─ MessageRecord.kt        ← Maps to :engine-core MessageRecord
│  ├─ platform/
│  │  ├─ DesktopPlatform.kt      ← Implements PlatformAdapter
│  │  ├─ DesktopSecretStore.kt   ← Windows Credential Manager / Linux Secret Service
│  │  └─ DesktopToolRegistry.kt  ← Registers desktop-specific tools
│  └─ sync/
│     └─ SyncCoordinator.kt      ← Orchestrates sync with Android
└─ src/test/kotlin/              ← Unit tests
```

### DesktopPlatform Implementation

```kotlin
class DesktopPlatform(
    private val database: DesktopDatabase,
    private val secretStore: DesktopSecretStore
) : PlatformAdapter {
    
    override suspend fun saveSessions(sessions: List<SessionRecord>) {
        // JDBC SQLite insert
    }
    
    override suspend fun loadSessions(): List<SessionRecord> {
        // JDBC SQLite query
    }
    
    override suspend fun saveSecret(key: String, value: String) {
        // Windows Credential Manager / Linux Secret Service
    }
    
    override suspend fun loadSecret(key: String): String? {
        // Windows Credential Manager / Linux Secret Service
    }
    
    override fun getPlatform(): Platform = Platform.DESKTOP
    
    override fun getWorkingDirectory(): File = System.getProperty("user.dir").toFile()
}
```

---

## 🔗 Record Mapping (EngineRecordMappers)

The bridge between Room entities and canonical records:

```kotlin
// In :app/data/db/EngineRecordMappers.kt
class EngineRecordMappers {
    
    fun toSessionEntity(record: SessionRecord): SessionEntity =
        SessionEntity(
            id = record.id,
            title = record.name,
            createdAt = record.createdAt,
            updatedAt = record.lastModifiedAt,
            // ... other fields
        )
    
    fun toSessionRecord(entity: SessionEntity): SessionRecord =
        SessionRecord(
            id = entity.id,
            workspaceId = entity.workspaceId ?: "",
            name = entity.title,
            createdAt = entity.createdAt,
            lastModifiedAt = entity.updatedAt,
            vectorClock = entity.vectorClockJson.decodeFromString(),
            tombstone = entity.tombstone
        )
    
    // Same for MessageRecord ↔ MessageEntity
}
```

---

## 📋 Package Naming Conventions

| Module | Package Prefix | Example |
|--------|---------------|---------|
| `:engine-core` | `com.ylprivate.engine` | `com.ylprivate.engine.agent.AgentEngine` |
| `:app` | `com.ylprivate.agents` | `com.ylprivate.agents.ui.ChatScreen` |
| `:desktop-jvm` | `com.ylprivate.desktop` | `com.ylprivate.desktop.ui.TuiApp` |

**Rule:** Never use `com.androidharness.app` in new code. All new modules use `com.ylprivate.*`.

---

## 🔧 Build Configuration

### `:engine-core/build.gradle.kts`

```kotlin
plugins {
    kotlin("jvm") version "2.0.0"
    kotlin("plugin.serialization") version "2.0.0"
}

java {
    sourceCompatibility = JavaVersion.VERSION_17
    targetCompatibility = JavaVersion.VERSION_17
}

dependencies {
    implementation("org.jetbrains.kotlin:kotlin-stdlib:2.0.0")
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-core:1.9.0")
    implementation("org.jetbrains.kotlinx:kotlinx-serialization-json:1.7.3")
    implementation("com.squareup.okhttp3:okhttp:4.12.0")
    implementation("io.ktor:ktor-client-core:2.3.12")
    implementation("io.ktor:ktor-client-cio:2.3.12")
    implementation("io.ktor:ktor-client-websockets:2.3.12")
    
    testImplementation("org.jetbrains.kotlin:kotlin-test:2.0.0")
    testImplementation("org.jetbrains.kotlinx:kotlinx-coroutines-test:1.9.0")
}
```

### Root `settings.gradle.kts`

```kotlin
include(":app")
include(":engine-core")
include(":desktop-jvm")
```

---

## 📊 File Count Summary

| Module | Kotlin Files (est.) | Lines (est.) |
|--------|---------------------|--------------|
| `:app` (existing) | 728 | ~173,000 |
| `:engine-core` (new) | ~40 | ~8,000 |
| `:desktop-jvm` (new) | ~25 | ~5,000 |
| **Total** | ~793 | ~186,000 |

---

## 📋 Task 0.4 Deliverable Checklist

- [x] `docs/architecture/MODULE_STRUCTURE.md` — This file
- [x] Module structure defined (:engine-core, :app, :desktop-jvm)
- [x] Dependency graph documented
- [x] Package naming conventions (`com.ylprivate.*`)
- [x] File organization specified
- [x] Platform adapter interface defined
- [x] Record mapping (EngineRecordMappers) specified
- [x] Build configuration outlined

---

**Next:** Phase 1 Task 1.1 — Create `:engine-core` module
