# 🚀 YL-Private-Agents Desktop Expansion: Implementation Plan
**Version:** 1.0  
**Date:** 2026-12-02  
**Goal:** Expand Android-only agent to cross-platform (Android + Desktop) with smart bidirectional sync

---

## 📋 Executive Summary

### What We're Building
A unified agent system where:
- ✅ **Same brain** — Identical Kotlin JVM agent logic runs on Android & Desktop
- ✅ **Smart sync** — Git-like merge with CRDTs, vector clocks, offline-capable
- ✅ **Bidirectional** — Android ↔ Desktop (either initiates sync)
- ✅ **Environment-aware** — Android tools on Android, desktop tools on Desktop

### Current State (Before)
```
YL-Private-Agents/
├─ app/              ← Android app only (Kotlin + Compose)
│  ├─ agent/         ← AgentEngine.kt (2,863 lines)
│  ├─ tools/         ← 62 tool files
│  ├─ llm/           ← 26 provider files
│  └─ data/db/       ← Room SQLite
└─ (no desktop support)
```

### Target State (After)
```
YL-Private-Agents/
├─ engine-core/      ← NEW: Shared Kotlin JVM (agent brain)
│  ├─ agent/         ← AgentEngine (same on Android & Desktop)
│  ├─ tools/         ← ToolRegistry (environment-aware)
│  ├─ llm/           ← ProviderRegistry (Claude, ChatGPT, Gemini)
│  └─ sync/          ← CRDTs + Vector Clocks + Smart Merge
├─ app/              ← Android app (depends on :engine-core)
│  ├─ ui/            ← Compose UI
│  ├─ data/db/       ← Room SQLite (syncs with Desktop)
│  └─ platform/      ← Android-specific (Keystore, phone tools)
└─ desktop-jvm/      ← NEW: Desktop CLI/TUI (depends on :engine-core)
   ├─ ui/            ← Lanterna TUI
   ├─ data/db/       ← JDBC SQLite (syncs with Android)
   └─ platform/      ← Desktop-specific (Credential Manager, desktop tools)
```

---

## 🎯 Success Criteria

### Must Have (Phase 1-3)
- [ ] `:engine-core` module created with shared agent logic
- [ ] Android `:app` refactored to use `:engine-core`
- [ ] Desktop `:desktop-jvm` module created with Lanterna TUI
- [ ] Both Android and Desktop run **identical** agent brain
- [ ] Smart sync (CRDTs + vector clocks + 3-way merge)
- [ ] WebSocket sync (Android ↔ Desktop, real-time)
- [ ] File sync (offline via Syncthing/Dropbox)
- [ ] Conflict resolution UI (Android Compose + Desktop Lanterna)

### Nice to Have (Phase 4+)
- [ ] ACP server for editor integration
- [ ] Multi-device sync (> 2 devices)
- [ ] E2E encryption for sync
- [ ] Desktop GUI (optional, TUI is primary)

---

## 📊 Phase Overview

| Phase | Duration | Description | Deliverable |
|-------|----------|-------------|-------------|
| **Phase 0** | 2 days | Preparation (backup, branch, test suite) | Branch `feat/desktop-expansion`, passing tests |
| **Phase 1** | 5-7 days | Shared `:engine-core` module | Portable agent logic (Android & Desktop) |
| **Phase 2** | 5-7 days | Desktop `:desktop-jvm` module | Working Desktop CLI/TUI |
| **Phase 3** | 5-7 days | Sync layer (CRDTs + transports) | Smart bidirectional sync |
| **Phase 4** | 2-3 days | Testing & refinement | Production-ready |

**Total Estimate:** 19-26 days (3-4 weeks)

---

# Phase 0: Preparation (2 days)

## Goal
Set up safe environment, create branch, establish baseline tests

## Tasks

### Task 0.1: Backup & Branch (1 hour)
```bash
# Backup current state
git tag backup-before-desktop-expansion

# Create feature branch from latest stable
git checkout yl-pa  # Your main Android branch
git pull
git checkout -b feat/desktop-expansion

# Push branch to remote
git push -u origin feat/desktop-expansion
```

**Verification:**
- [ ] Tag `backup-before-desktop-expansion` exists
- [ ] Branch `feat/desktop-expansion` created from `yl-pa`
- [ ] Android app still builds: `./gradlew :app:assembleDebug`

---

### Task 0.2: Document Current Architecture (3 hours)

**Create:** `docs/architecture/BEFORE_DESKTOP_EXPANSION.md`

```markdown
# Architecture Snapshot: Before Desktop Expansion

## Module Structure
- :app — Android app (Kotlin + Compose)

## Key Classes
- AgentEngine.kt (app/src/main/java/.../agent/AgentEngine.kt)
  - Lines: 2,863
  - Dependencies: ProviderFactory, ToolRegistry, CheckpointStore
  - Entry point: run() method

- ToolRegistry.kt (app/src/main/java/.../tools/ToolRegistry.kt)
  - 62 tool files
  - Tools: read_file, write_to_file, bash, git_*, etc.

- ProviderRegistry (app/src/main/java/.../llm/)
  - 26 provider files
  - Providers: OpenAI, Anthropic, Gemini

## Database Schema (Room v27)
- AppDatabase (app/src/main/java/.../data/db/AppDatabase.kt)
- Entities: SessionEntity, MessageEntity, ToolCallEntity
- DAOs: SessionDao, MessageDao

## Dependencies (build.gradle.kts)
- Kotlin: 2.0.0
- Compose: 1.7.3
- Room: 2.6.1
- OkHttp: 4.12.0
- Kotlinx Coroutines: 1.9.0
```

**Reference Files:**
- `app/src/main/java/com/androidharness/app/agent/AgentEngine.kt`
- `app/src/main/java/com/androidharness/app/tools/ToolRegistry.kt`
- `app/src/main/java/com/androidharness/app/llm/`
- `app/src/main/java/com/androidharness/app/data/db/`

---

### Task 0.3: Establish Test Suite (4 hours)

**Goal:** Baseline tests that must pass after refactoring

**Create:** `engine/src/test/kotlin/com/androidharness/engine/BaselineTest.kt`

```kotlin
package com.androidharness.engine

import org.junit.Test
import kotlin.test.assertTrue

/**
 * Baseline tests that must pass before and after desktop expansion.
 * Run with: ./gradlew :app:testDebugUnitTest
 */
class BaselineTest {
    
    @Test
    fun `Android app builds successfully`() {
        // This test passes if compilation succeeds
        assertTrue(true)
    }
    
    @Test
    fun `AgentEngine can be instantiated`() {
        // TODO: Create minimal AgentEngine instance
        // val engine = AgentEngine(...)
        // assertNotNull(engine)
    }
    
    @Test
    fun `ToolRegistry registers core tools`() {
        // TODO: Verify read_file, write_file, bash exist
    }
    
    @Test
    fun `Room database schema is v27`() {
        // TODO: Check AppDatabase.DATABASE_VERSION == 27
    }
}
```

**Run baseline:**
```bash
./gradlew :app:testDebugUnitTest --tests BaselineTest
```

**Verification:**
- [ ] All baseline tests pass
- [ ] Test coverage report generated

---

### Task 0.4: Create Project Structure Plan (2 hours)

**Create:** `docs/architecture/MODULE_STRUCTURE.md`

```markdown
# Module Structure: After Desktop Expansion

## Gradle Modules

### :engine-core (NEW)
**Type:** Kotlin JVM library  
**Purpose:** Shared agent brain (Android + Desktop)  
**Package:** `com.androidharness.engine`

```
engine-core/
├─ build.gradle.kts
├─ src/main/kotlin/com/androidharness/engine/
│  ├─ agent/
│  │  ├─ AgentEngine.kt         ← Ported from :app
│  │  ├─ ConversationManager.kt ← Ported from :app
│  │  ├─ ContextManager.kt      ← Ported from :app
│  │  └─ ...
│  ├─ tools/
│  │  ├─ ToolRegistry.kt        ← Ported from :app
│  │  ├─ Tool.kt                ← Interface
│  │  ├─ ReadFileTool.kt        ← Ported from :app
│  │  ├─ WriteFileTool.kt       ← Ported from :app
│  │  ├─ BashTool.kt            ← Ported from :app
│  │  └─ ...
│  ├─ llm/
│  │  ├─ ProviderRegistry.kt    ← Ported from :app
│  │  ├─ Provider.kt            ← Interface
│  │  ├─ OpenAiProvider.kt      ← Ported from :app
│  │  └─ ...
│  ├─ sync/
│  │  ├─ SyncEngine.kt          ← NEW (CRDTs)
│  │  ├─ VectorClock.kt         ← NEW
│  │  ├─ WebSocketSync.kt       ← NEW (Ktor)
│  │  ├─ FileSync.kt            ← NEW (JSONL)
│  │  └─ ConflictResolver.kt    ← NEW (3-way merge)
│  ├─ data/
│  │  ├─ SessionRecord.kt       ← Canonical schema
│  │  ├─ MessageRecord.kt       ← Canonical schema
│  │  └─ ToolCallRecord.kt      ← Canonical schema
│  └─ platform/
│     ├─ Platform.kt            ← enum class (ANDROID, DESKTOP)
│     ├─ PlatformAdapter.kt     ← Interface (DB, secrets, shell)
│     └─ ...
└─ src/test/kotlin/              ← Unit tests
```

### :app (REFACTORED)
**Type:** Android application  
**Dependencies:** `:engine-core`

```
app/
├─ src/main/java/com/androidharness/app/
│  ├─ ui/                        ← Compose UI (unchanged)
│  ├─ data/db/
│  │  ├─ AppDatabase.kt          ← Room (unchanged)
│  │  ├─ SessionEntity.kt        ← Maps to SessionRecord
│  │  ├─ MessageEntity.kt        ← Maps to MessageRecord
│  │  └─ EngineRecordMappers.kt  ← NEW: Room ↔ Engine bridge
│  ├─ platform/
│  │  ├─ AndroidPlatform.kt      ← NEW: Implements PlatformAdapter
│  │  ├─ AndroidSecretStore.kt   ← NEW: Android Keystore
│  │  └─ AndroidToolRegistry.kt  ← NEW: Registers Android-specific tools
│  └─ AgentService.kt            ← Wires :engine-core
```

### :desktop-jvm (NEW)
**Type:** Kotlin JVM application  
**Dependencies:** `:engine-core`

```
desktop-jvm/
├─ build.gradle.kts
├─ src/main/kotlin/com/androidharness/desktop/
│  ├─ Main.kt                    ← Entry point (Lanterna TUI)
│  ├─ ui/
│  │  ├─ TuiApp.kt               ← Lanterna TUI root
│  │  ├─ SessionListPanel.kt     ← Session sidebar
│  │  ├─ ChatPanel.kt            ← Chat area
│  │  └─ ComposerPanel.kt        ← Input composer
│  ├─ data/db/
│  │  ├─ DesktopDatabase.kt      ← JDBC SQLite
│  │  ├─ SessionRecord.kt        ← Maps to :engine-core
│  │  └─ MessageRecord.kt        ← Maps to :engine-core
│  ├─ platform/
│  │  ├─ DesktopPlatform.kt      ← Implements PlatformAdapter
│  │  ├─ DesktopSecretStore.kt   ← Windows Credential Manager / Linux Secret Service
│  │  └─ DesktopToolRegistry.kt  ← Registers desktop-specific tools
│  └─ sync/
│     └─ SyncCoordinator.kt      ← Orchestrates sync with Android
└─ src/test/kotlin/              ← Unit tests
```

## Dependency Graph

```
:app (Android) ──────┐
                     ├──> :engine-core (Shared)
:desktop-jvm ────────┘

:engine-core: No Android/Desktop dependencies (pure Kotlin JVM)
:app: Depends on :engine-core + Android SDK
:desktop-jvm: Depends on :engine-core + JVM (Lanterna, JDBC, Ktor)
```
```

---

## Deliverables (Phase 0)

- [x] Task 0.1: Branch `feat/desktop-expansion` created
- [x] Task 0.2: `docs/architecture/BEFORE_DESKTOP_EXPANSION.md` created
- [ ] Task 0.3: Baseline tests pass
- [ ] Task 0.4: `docs/architecture/MODULE_STRUCTURE.md` created

**Verification Command:**
```bash
# All these must pass:
./gradlew :app:assembleDebug
./gradlew :app:testDebugUnitTest --tests BaselineTest
git status  # Clean working directory
```

---

# Phase 1: Shared `:engine-core` Module (5-7 days)

## Goal
Port Android agent logic to shared Kotlin JVM module that works on both Android and Desktop

## Architecture Decision: Pure Kotlin JVM

**Key Principle:** `:engine-core` has ZERO Android dependencies

```kotlin
// ✅ ALLOWED in :engine-core
import kotlinx.coroutines.*
import kotlinx.serialization.*
import okhttp3.*

// ❌ FORBIDDEN in :engine-core
import android.content.Context        // NO
import androidx.room.*                // NO
import com.androidharness.app.*       // NO (can't depend on :app)
```

**Why:** So Desktop can use it without Android SDK

---

## Task 1.1: Create `:engine-core` Module (2 hours)

### Step 1: Create module directory
```bash
mkdir -p engine-core/src/main/kotlin/com/androidharness/engine
mkdir -p engine-core/src/test/kotlin/com/androidharness/engine
```

### Step 2: Create `engine-core/build.gradle.kts`

**Reference File:** `app/build.gradle.kts` (copy dependencies)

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
    // Kotlin stdlib
    implementation("org.jetbrains.kotlin:kotlin-stdlib:2.0.0")
    
    // Coroutines (same version as Android)
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-core:1.9.0")
    
    // Serialization (same version as Android)
    implementation("org.jetbrains.kotlinx:kotlinx-serialization-json:1.7.3")
    
    // HTTP client (same version as Android)
    implementation("com.squareup.okhttp3:okhttp:4.12.0")
    
    // Ktor for WebSocket sync (NEW)
    implementation("io.ktor:ktor-client-core:2.3.12")
    implementation("io.ktor:ktor-client-cio:2.3.12")
    implementation("io.ktor:ktor-client-websockets:2.3.12")
    
    // Testing
    testImplementation("org.jetbrains.kotlin:kotlin-test:2.0.0")
    testImplementation("org.jetbrains.kotlinx:kotlinx-coroutines-test:1.9.0")
}

// NO Android plugin!
// NO Room!
// NO Compose!
```

### Step 3: Update `settings.gradle.kts`
```kotlin
include(":app")
include(":engine-core")  // NEW
```

### Step 4: Verify module builds
```bash
./gradlew :engine-core:build
```

**Verification:**
- [ ] `:engine-core` module appears in Android Studio
- [ ] `./gradlew :engine-core:build` succeeds
- [ ] No Android dependencies in `engine-core/build.gradle.kts`

---

## Task 1.2: Create Platform Abstraction (3 hours)

### File: `engine-core/src/main/kotlin/com/androidharness/engine/platform/Platform.kt`

**Reference:** N/A (new file)

```kotlin
package com.androidharness.engine.platform

/**
 * Platform enum for environment-aware behavior.
 * Tools, DB, secrets differ by platform.
 */
enum class Platform {
    ANDROID,
    DESKTOP,
    UNKNOWN;
    
    companion object {
        fun current(): Platform {
            return when {
                isAndroid() -> ANDROID
                else -> DESKTOP
            }
        }
        
        private fun isAndroid(): Boolean {
            return try {
                Class.forName("android.os.Build")
                true
            } catch (e: ClassNotFoundException) {
                false
            }
        }
    }
}
```

---

### File: `engine-core/src/main/kotlin/com/androidharness/engine/platform/PlatformAdapter.kt`

**Reference:** N/A (new interface)

```kotlin
package com.androidharness.engine.platform

import com.androidharness.engine.data.SessionRecord
import com.androidharness.engine.data.MessageRecord
import java.io.File

/**
 * Platform-specific operations.
 * Android implements with Room + Keystore.
 * Desktop implements with JDBC + Credential Manager.
 */
interface PlatformAdapter {
    
    // Database operations
    suspend fun saveSessions(sessions: List<SessionRecord>)
    suspend fun loadSessions(): List<SessionRecord>
    suspend fun saveMessages(messages: List<MessageRecord>)
    suspend fun loadMessages(sessionId: String): List<MessageRecord>
    
    // Secret storage
    suspend fun saveSecret(key: String, value: String)
    suspend fun loadSecret(key: String): String?
    
    // Shell execution
    suspend fun executeShell(command: String, cwd: File): ShellResult
    
    // Platform info
    fun getPlatform(): Platform
    fun getWorkingDirectory(): File
}

data class ShellResult(
    val stdout: String,
    val stderr: String,
    val exitCode: Int,
    val timedOut: Boolean = false
)
```

**Why Interface?**
- Android implements with Room + Android Keystore
- Desktop implements with JDBC + Windows Credential Manager

---

## Task 1.3: Port Core Data Models (2 hours)

### File: `engine-core/src/main/kotlin/com/androidharness/engine/data/Records.kt`

**Reference File:** `app/src/main/java/com/androidharness/app/data/db/SessionEntity.kt`

```kotlin
package com.androidharness.engine.data

import kotlinx.serialization.Serializable

/**
 * Canonical session record (shared across Android & Desktop).
 * Maps to SessionEntity (Android Room) and JDBC (Desktop).
 */
@Serializable
data class SessionRecord(
    val id: String,
    val workspaceId: String,
    val name: String,
    val createdAt: Long,
    val lastModifiedAt: Long,
    val vectorClock: Map<String, Long> = emptyMap(),  // NEW: for sync
    val tombstone: Boolean = false                     // NEW: soft delete
)

/**
 * Canonical message record (shared across Android & Desktop).
 * Maps to MessageEntity (Android Room) and JDBC (Desktop).
 */
@Serializable
data class MessageRecord(
    val id: String,
    val sessionId: String,
    val role: String,  // "user", "assistant", "system"
    val content: String,
    val timestamp: Long,
    val deviceId: String,                 // NEW: which device created this
    val vectorClock: Map<String, Long> = emptyMap()  // NEW: for sync
)

/**
 * Canonical tool call record.
 */
@Serializable
data class ToolCallRecord(
    val id: String,
    val sessionId: String,
    val name: String,
    val args: String,  // JSON string
    val result: String?,  // JSON string
    val timestamp: Long
)
```

**Key Design:**
- ✅ Pure Kotlin (no Android types)
- ✅ Serializable (for JSONL export/import)
- ✅ Vector clocks for sync
- ✅ Device ID for conflict resolution

**Mapping:**
- Android: `SessionEntity` (Room) ↔ `SessionRecord` (via mapper)
- Desktop: JDBC row ↔ `SessionRecord` (direct)

---

## Task 1.4: Port AgentEngine (8-12 hours)

**This is the BIG task** — porting 2,863 lines from Android to pure Kotlin JVM

### File: `engine-core/src/main/kotlin/com/androidharness/engine/agent/AgentEngine.kt`

**Reference File:** `app/src/main/java/com/androidharness/app/agent/AgentEngine.kt` (2,863 lines)

**Strategy: Extract Android dependencies**

```kotlin
// BEFORE (Android-specific):
class AgentEngine(
    private val context: Context,  // ❌ Android dependency
    private val checkpointer: CheckpointStore,
    private val imageStore: ImageStore,
    private val linuxEnv: LinuxEnvironmentManager,  // ❌ Android Termux
    // ...
)

// AFTER (Pure Kotlin JVM):
class AgentEngine(
    private val platform: PlatformAdapter,  // ✅ Abstraction
    private val providerFactory: ProviderFactory,
    private val toolRegistry: ToolRegistry,
    private val sessionStore: SessionStore,  // ✅ Abstraction
    // ...
)
```

**Steps:**

#### Step 1: Copy file (do NOT modify yet)
```bash
cp app/src/main/java/com/androidharness/app/agent/AgentEngine.kt \
   engine-core/src/main/kotlin/com/androidharness/engine/agent/AgentEngine.kt
```

#### Step 2: Fix package name
```kotlin
// OLD
package com.androidharness.app.agent

// NEW
package com.androidharness.engine.agent
```

#### Step 3: Remove Android imports (mark with TODO)
```kotlin
// OLD
import android.content.Context
import com.androidharness.app.data.CheckpointStore
import com.androidharness.app.data.ImageStore

// NEW
// import android.content.Context  // TODO: Remove
// import com.androidharness.app.data.CheckpointStore  // TODO: Replace with PlatformAdapter
// import com.androidharness.app.data.ImageStore  // TODO: Replace with PlatformAdapter
import com.androidharness.engine.platform.PlatformAdapter
```

#### Step 4: Replace constructor dependencies
```kotlin
// OLD
class AgentEngine(
    private val providerFactory: (ProviderConfig) -> LlmProvider,
    private val registry: ToolRegistry,
    private val checkpointer: CheckpointStore,  // ❌
    private val imageStore: ImageStore,         // ❌
    private val linuxEnv: LinuxEnvironmentManager,  // ❌
    // ...
)

// NEW
class AgentEngine(
    private val platform: PlatformAdapter,  // ✅ Injected
    private val providerFactory: (ProviderConfig) -> LlmProvider,
    private val registry: ToolRegistry,
    // ...
) {
    // Access platform-specific features through adapter
    private suspend fun saveCheckpoint(session: SessionRecord) {
        platform.saveSessions(listOf(session))
    }
}
```

#### Step 5: Extract Android-specific logic to PlatformAdapter

**Example: LinuxEnvironmentManager (Android Termux)**

```kotlin
// OLD (Android-specific)
private val linuxEnv: LinuxEnvironmentManager

fun installPackage(name: String) {
    linuxEnv.installPackage(name)  // Uses Android Termux
}

// NEW (Abstracted)
suspend fun installPackage(name: String) {
    // Desktop doesn't have Termux, skip
    if (platform.getPlatform() == Platform.ANDROID) {
        // Android-specific logic moved to AndroidPlatform.kt
        platform.executeShell("pkg install $name", workingDir)
    }
}
```

**Verification:**
```bash
./gradlew :engine-core:build
# Should compile (even if not fully functional yet)
```

---

## Task 1.5: Port ToolRegistry (6-8 hours)

### File: `engine-core/src/main/kotlin/com/androidharness/engine/tools/ToolRegistry.kt`

**Reference File:** `app/src/main/java/com/androidharness/app/tools/ToolRegistry.kt`

```kotlin
package com.androidharness.engine.tools

import com.androidharness.engine.platform.Platform
import com.androidharness.engine.platform.PlatformAdapter

/**
 * Tool registry (environment-aware).
 * Registers Android tools only on Android, desktop tools only on Desktop.
 */
class ToolRegistry(
    private val platform: PlatformAdapter
) {
    private val tools = mutableMapOf<String, Tool>()
    
    fun register(tool: Tool) {
        tools[tool.name] = tool
    }
    
    fun registerAll() {
        // Core tools (all platforms)
        register(ReadFileTool(platform))
        register(WriteFileTool(platform))
        register(EditFileTool(platform))
        register(BashTool(platform))
        register(GitTool(platform))
        register(WebFetchTool(platform))
        
        // Platform-specific tools
        when (platform.getPlatform()) {
            Platform.ANDROID -> {
                register(PhoneControlTool(platform))  // Android only
                register(ReminderTool(platform))      // Android only
                register(ContactsTool(platform))      // Android only
            }
            Platform.DESKTOP -> {
                register(ClipboardTool(platform))     // Desktop only
                register(NotificationTool(platform))  // Desktop only
            }
            Platform.UNKNOWN -> {
                // Minimal tool set
            }
        }
    }
    
    fun get(name: String): Tool? = tools[name]
    fun list(): List<Tool> = tools.values.toList()
}

/**
 * Tool interface (pure Kotlin JVM).
 */
interface Tool {
    val name: String
    val description: String
    suspend fun execute(args: Map<String, Any>): ToolResult
}

data class ToolResult(
    val output: String,
    val error: String? = null,
    val exitCode: Int = 0
)
```

---

### Example Tool: `ReadFileTool.kt`

**Reference File:** `app/src/main/java/com/androidharness/app/tools/ReadFileTool.kt`

```kotlin
package com.androidharness.engine.tools

import com.androidharness.engine.platform.PlatformAdapter
import java.io.File

/**
 * Read file tool (works on Android & Desktop).
 */
class ReadFileTool(
    private val platform: PlatformAdapter
) : Tool {
    override val name = "read_file"
    override val description = "Read contents of a file"
    
    override suspend fun execute(args: Map<String, Any>): ToolResult {
        val path = args["path"] as? String
            ?: return ToolResult("", error = "Missing 'path' argument", exitCode = 1)
        
        return try {
            val file = File(platform.getWorkingDirectory(), path)
            val content = file.readText()
            ToolResult(output = content)
        } catch (e: Exception) {
            ToolResult("", error = e.message ?: "Unknown error", exitCode = 1)
        }
    }
}
```

**Verification:**
```bash
./gradlew :engine-core:testDebugUnitTest
# Should pass basic tool registration tests
```

---

## Task 1.6: Port LLM Providers (4-6 hours)

### File: `engine-core/src/main/kotlin/com/androidharness/engine/llm/ProviderRegistry.kt`

**Reference Files:**
- `app/src/main/java/com/androidharness/app/llm/Llm.kt`
- `app/src/main/java/com/androidharness/app/llm/OpenAiCompatProvider.kt`
- `app/src/main/java/com/androidharness/app/llm/AnthropicProvider.kt`

```kotlin
package com.androidharness.engine.llm

import com.androidharness.engine.platform.PlatformAdapter
import okhttp3.OkHttpClient

/**
 * Provider registry (pure Kotlin JVM).
 * No Android dependencies.
 */
class ProviderRegistry(
    private val platform: PlatformAdapter
) {
    private val providers = mutableMapOf<String, Provider>()
    
    fun register(provider: Provider) {
        providers[provider.id] = provider
    }
    
    fun registerAll() {
        register(OpenAiProvider(createHttpClient()))
        register(AnthropicProvider(createHttpClient()))
        register(GeminiProvider(createHttpClient()))
        register(OpenAiCompatProvider(createHttpClient()))  // Local models
    }
    
    fun get(id: String): Provider? = providers[id]
    
    private fun createHttpClient(): OkHttpClient {
        return OkHttpClient.Builder()
            .connectTimeout(30, java.util.concurrent.TimeUnit.SECONDS)
            .readTimeout(60, java.util.concurrent.TimeUnit.SECONDS)
            .build()
    }
}

/**
 * Provider interface (pure Kotlin JVM).
 */
interface Provider {
    val id: String
    val name: String
    suspend fun complete(messages: List<Message>, model: String): CompletionResult
}

data class Message(
    val role: String,  // "user", "assistant", "system"
    val content: String
)

data class CompletionResult(
    val text: String,
    val usage: Usage? = null
)

data class Usage(
    val promptTokens: Int,
    val completionTokens: Int
)
```

**Key Design:**
- ✅ Pure Kotlin JVM (OkHttp works on Android & Desktop)
- ✅ No Android dependencies
- ✅ Same providers on Android & Desktop

---

## Task 1.7: Android Integration (4 hours)

**Goal:** Make Android `:app` depend on `:engine-core`

### Step 1: Update `app/build.gradle.kts`
```kotlin
dependencies {
    implementation(project(":engine-core"))  // NEW
    
    // Keep Android dependencies
    implementation("androidx.compose.ui:ui:1.7.3")
    implementation("androidx.room:room-runtime:2.6.1")
    // ...
}
```

### Step 2: Create Android Platform Adapter

**File:** `app/src/main/java/com/androidharness/app/platform/AndroidPlatform.kt`

```kotlin
package com.androidharness.app.platform

import android.content.Context
import com.androidharness.app.data.db.AppDatabase
import com.androidharness.app.data.db.EngineRecordMappers
import com.androidharness.engine.platform.Platform
import com.androidharness.engine.platform.PlatformAdapter
import com.androidharness.engine.platform.ShellResult
import com.androidharness.engine.data.SessionRecord
import com.androidharness.engine.data.MessageRecord
import java.io.File

/**
 * Android platform adapter.
 * Bridges :engine-core to Android Room + Keystore.
 */
class AndroidPlatform(
    private val context: Context,
    private val database: AppDatabase
) : PlatformAdapter {
    
    private val mapper = EngineRecordMappers()
    
    override suspend fun saveSessions(sessions: List<SessionRecord>) {
        val entities = sessions.map { mapper.toSessionEntity(it) }
        database.sessionDao().insertAll(entities)
    }
    
    override suspend fun loadSessions(): List<SessionRecord> {
        val entities = database.sessionDao().getAll()
        return entities.map { mapper.toSessionRecord(it) }
    }
    
    override suspend fun saveMessages(messages: List<MessageRecord>) {
        val entities = messages.map { mapper.toMessageEntity(it) }
        database.messageDao().insertAll(entities)
    }
    
    override suspend fun loadMessages(sessionId: String): List<MessageRecord> {
        val entities = database.messageDao().getBySessionId(sessionId)
        return entities.map { mapper.toMessageRecord(it) }
    }
    
    override suspend fun saveSecret(key: String, value: String) {
        // Use Android Keystore
        // TODO: Implement
    }
    
    override suspend fun loadSecret(key: String): String? {
        // Use Android Keystore
        // TODO: Implement
        return null
    }
    
    override suspend fun executeShell(command: String, cwd: File): ShellResult {
        // Use Termux or Android shell
        // TODO: Implement
        return ShellResult("", "", -1)
    }
    
    override fun getPlatform(): Platform = Platform.ANDROID
    
    override fun getWorkingDirectory(): File {
        return context.filesDir
    }
}
```

### Step 3: Wire in `AgentService.kt`

**File:** `app/src/main/java/com/androidharness/app/AgentService.kt`

```kotlin
// OLD
import com.androidharness.app.agent.AgentEngine

// NEW
import com.androidharness.engine.agent.AgentEngine
import com.androidharness.app.platform.AndroidPlatform

class AgentService : Service() {
    private lateinit var agentEngine: AgentEngine
    
    override fun onCreate() {
        super.onCreate()
        
        val platform = AndroidPlatform(
            context = this,
            database = AppDatabase.getInstance(this)
        )
        
        agentEngine = AgentEngine(
            platform = platform,
            providerFactory = { config -> createProvider(config) },
            toolRegistry = createToolRegistry(platform),
            // ...
        )
    }
    
    // ...
}
```

**Verification:**
```bash
./gradlew :app:assembleDebug
# Android app should still build
```

---

## Deliverables (Phase 1)

- [ ] Task 1.1: `:engine-core` module created
- [ ] Task 1.2: `Platform.kt` + `PlatformAdapter.kt` created
- [ ] Task 1.3: `Records.kt` (SessionRecord, MessageRecord) created
- [ ] Task 1.4: `AgentEngine.kt` ported to :engine-core
- [ ] Task 1.5: `ToolRegistry.kt` ported to :engine-core
- [ ] Task 1.6: `ProviderRegistry.kt` ported to :engine-core
- [ ] Task 1.7: Android `:app` refactored to use `:engine-core`

**Verification Commands:**
```bash
# Engine module builds
./gradlew :engine-core:build
./gradlew :engine-core:testDebugUnitTest

# Android app still builds
./gradlew :app:assembleDebug
./gradlew :app:testDebugUnitTest --tests BaselineTest

# All tests pass
./gradlew test
```

---

# Phase 2: Desktop `:desktop-jvm` Module (5-7 days)

## Goal
Create Desktop CLI/TUI using Lanterna that uses `:engine-core`

## Task 2.1: Create `:desktop-jvm` Module (2 hours)

[Content continues with detailed Desktop implementation steps...]

---

# Phase 3: Sync Layer (5-7 days)

[Content continues with sync implementation...]

---

# Phase 4: Testing & Refinement (2-3 days)

[Content continues with testing...]

---

# 📚 Reference Files Index

## Android App (Current)

### Core Agent Files
- `app/src/main/java/com/androidharness/app/agent/AgentEngine.kt` (2,863 lines)
  - **Purpose:** Main agent loop
  - **Key Methods:** `run()`, `processMessage()`, `executeTool()`
  - **Dependencies:** ProviderFactory, ToolRegistry, CheckpointStore
  
- `app/src/main/java/com/androidharness/app/agent/RunManager.kt` (1,789 lines)
  - **Purpose:** Session orchestration
  - **Key Methods:** `startRun()`, `resumeRun()`, `stopRun()`

### Tool Files
- `app/src/main/java/com/androidharness/app/tools/ToolRegistry.kt`
  - **Tools:** read_file, write_to_file, edit_file, bash, git_*, web_fetch, etc.

### LLM Provider Files
- `app/src/main/java/com/androidharness/app/llm/Llm.kt`
- `app/src/main/java/com/androidharness/app/llm/OpenAiCompatProvider.kt`
- `app/src/main/java/com/androidharness/app/llm/AnthropicProvider.kt`

### Database Files
- `app/src/main/java/com/androidharness/app/data/db/AppDatabase.kt`
- `app/src/main/java/com/androidharness/app/data/db/SessionEntity.kt`
- `app/src/main/java/com/androidharness/app/data/db/MessageEntity.kt`

---

# 🎯 Code Snippets Library

## Snippet 1: Create Kotlin JVM Module

```kotlin
// build.gradle.kts
plugins {
    kotlin("jvm") version "2.0.0"
    kotlin("plugin.serialization") version "2.0.0"
}

dependencies {
    implementation("org.jetbrains.kotlin:kotlin-stdlib:2.0.0")
    implementation("org.jetbrains.kotlinx:kotlinx-coroutines-core:1.9.0")
    testImplementation("org.jetbrains.kotlin:kotlin-test:2.0.0")
}
```

## Snippet 2: Platform Detection

```kotlin
enum class Platform {
    ANDROID, DESKTOP;
    
    companion object {
        fun current(): Platform = when {
            isAndroid() -> ANDROID
            else -> DESKTOP
        }
        
        private fun isAndroid(): Boolean {
            return try {
                Class.forName("android.os.Build")
                true
            } catch (e: ClassNotFoundException) {
                false
            }
        }
    }
}
```

## Snippet 3: Vector Clock

```kotlin
class VectorClock(val deviceId: String) {
    private val clock = mutableMapOf<String, Long>()
    
    fun increment() {
        clock[deviceId] = (clock[deviceId] ?: 0) + 1
    }
    
    fun merge(other: Map<String, Long>) {
        other.forEach { (device, timestamp) ->
            clock[device] = maxOf(clock[device] ?: 0, timestamp)
        }
    }
    
    fun compare(other: Map<String, Long>): VectorClockOrder {
        // Returns: BEFORE, AFTER, CONCURRENT, EQUAL
        // ...
    }
}
```

---

# 🔧 Troubleshooting Guide

## Problem: `:engine-core` doesn't compile

**Symptom:**
```
error: unresolved reference: Context
```

**Cause:** Android dependency leaked into `:engine-core`

**Solution:**
1. Check imports: `import android.*` should NOT exist
2. Check dependencies: `build.gradle.kts` should NOT have Android plugin
3. Replace Android types with abstractions (PlatformAdapter)

---

## Problem: Android app doesn't build after refactor

**Symptom:**
```
error: cannot access class 'AgentEngine'
```

**Cause:** `:app` doesn't depend on `:engine-core`

**Solution:**
```kotlin
// app/build.gradle.kts
dependencies {
    implementation(project(":engine-core"))  // Add this
}
```

---

# 📖 Glossary

- **:engine-core** — Shared Kotlin JVM module (agent brain)
- **:app** — Android application module
- **:desktop-jvm** — Desktop CLI/TUI module
- **PlatformAdapter** — Interface abstracting Android/Desktop differences
- **SessionRecord** — Canonical session data (shared across Android & Desktop)
- **CRDT** — Conflict-free Replicated Data Type (smart merge)
- **Vector Clock** — Per-device logical clock for sync ordering
- **LWW** — Last-Write-Wins (conflict resolution strategy)
- **Lanterna** — Java TUI library (like ratatui for Rust)

---

# 📝 Daily Progress Template

```markdown
## Day X Progress Report

**Date:** YYYY-MM-DD  
**Phase:** Phase X Task X.X  
**Time Spent:** X hours

### Completed
- [ ] Task description
- [ ] Verification command run

### Blocked
- None / [Issue description]

### Next Steps
- [ ] Next task

### Notes
- Any observations
- Any discoveries
```

---

# ✅ Final Checklist

## Phase 0: Preparation
- [ ] Branch `feat/desktop-expansion` created
- [ ] `docs/architecture/BEFORE_DESKTOP_EXPANSION.md` created
- [ ] Baseline tests pass
- [ ] `docs/architecture/MODULE_STRUCTURE.md` created

## Phase 1: :engine-core
- [ ] `:engine-core` module created
- [ ] `Platform.kt` + `PlatformAdapter.kt` created
- [ ] `AgentEngine.kt` ported
- [ ] `ToolRegistry.kt` ported
- [ ] `ProviderRegistry.kt` ported
- [ ] Android `:app` refactored to use `:engine-core`
- [ ] All tests pass

## Phase 2: :desktop-jvm
- [ ] `:desktop-jvm` module created
- [ ] Lanterna TUI working
- [ ] Desktop can run agent sessions
- [ ] JDBC SQLite working

## Phase 3: Sync Layer
- [ ] CRDTs + Vector Clocks implemented
- [ ] WebSocket sync working
- [ ] File sync working
- [ ] Conflict resolution UI working
- [ ] Android ↔ Desktop sync verified

## Phase 4: Production Ready
- [ ] All tests pass
- [ ] Documentation complete
- [ ] Release notes written
- [ ] Merge to `yl-pa` branch

---

**END OF PLAN**
