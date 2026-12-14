<div align="center">

# ✦ Askwise

**A fast, private, cross-platform AI chat app built with Flutter.**

Streams replies from any OpenAI-compatible API, keeps your conversations on your device, and runs out of the box in demo mode without an API key.

<br>

![Flutter](https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3.13-0175C2?logo=dart&logoColor=white)
![Riverpod](https://img.shields.io/badge/state-Riverpod%203-5B4BEA)
![Platforms](https://img.shields.io/badge/platforms-Android%20·%20iOS%20·%20Web%20·%20Desktop-9333EA)
[![CI](https://github.com/HammasT1/Askwise/actions/workflows/ci.yml/badge.svg)](https://github.com/HammasT1/Askwise/actions/workflows/ci.yml)
![Tests](https://img.shields.io/badge/tests-170%20passing-2EA44F)
![Coverage](https://img.shields.io/badge/coverage%20%28domain%20%2B%20data%29-96%25-2EA44F)

<br>

[Features](#-features) ·
[Screenshots](#-screenshots) ·
[Quick start](#-quick-start) ·
[Connect a real API key](#-connect-a-real-api-key) ·
[Architecture](#-architecture) ·
[Project structure](#-project-structure) ·
[Testing](#-testing)

</div>

---

## ✨ Features

<table>
<tr>
<td width="50%" valign="top">

### 💬 Chat
- Live token streaming with a blinking cursor
- **Stop** cancels the HTTP request and keeps the partial reply, marked *stopped*
- Copy, regenerate, and edit-and-resend the last message
- Long-press menu with haptic feedback
- Markdown with syntax-highlighted code blocks: language label, copy button, horizontal scroll
- Smart auto-scroll that pauses when you scroll up, plus a *jump to latest* button
- Sticky day headers

</td>
<td width="50%" valign="top">

### 🗂 Conversations
- Create, continue, rename and search
- Delete with an **Undo** snackbar
- Titles generated automatically from the first message
- Everything is stored locally in SQLite (drift)

### 🛡 Reliable by design
- Clear error states with retry: network, invalid key, rate limit
- Offline banner; the input is disabled while offline
- Retries with exponential backoff, cancellable at any time

</td>
</tr>
<tr>
<td width="50%" valign="top">

### 🎨 Design
- Light and dark themes, with an in-app override
- Gradient user bubbles and glass surfaces, with a cheaper fallback
- Slow animated background drawn with a `CustomPainter`, about 15 fps, paused offscreen
- Shared-axis, fade-through and Hero transitions
- Responsive: two panes on tablets, desktop and web; one pane on phones
- System fonts only; no asset files required

</td>
<td width="50%" valign="top">

### ♿ Accessible & secure
- Semantic labels and 48 dp touch targets
- Text scaling up to 200%; respects reduce-motion
- API key **and** base URL kept in platform secure storage
- Secrets are never logged: in debug builds the HTTP logger prints only the path and status

</td>
</tr>
</table>

---

## 📸 Screenshots

> Screenshots are placeholders. Save images to `docs/screenshots/` using the file names below and they will appear here.

| Light | Dark | Wide (two-pane) |
| :---: | :---: | :---: |
| ![Chat, light theme](docs/screenshots/chat_light.png) | ![Chat, dark theme](docs/screenshots/chat_dark.png) | ![Two-pane layout](docs/screenshots/two_pane.png) |
| **Onboarding** | **Code blocks** | **Settings** |
| ![Onboarding](docs/screenshots/onboarding.png) | ![Code block](docs/screenshots/code_block.png) | ![Settings](docs/screenshots/settings.png) |

---

## 🚀 Quick start

**Requirements:** Flutter 3.47 (stable) or newer, Dart 3.13 or newer.

```bash
git clone https://github.com/HammasT1/Askwise.git
cd Askwise
flutter pub get
dart run build_runner build   # regenerates *.g.dart / *.freezed.dart (already committed)
flutter run                   # debug builds start in demo mode, no key needed
```

> [!TIP]
> Generated files are committed, so `build_runner` is only needed after you change a model, provider or table. This version of `build_runner` no longer takes `--delete-conflicting-outputs`.

### 🧪 Demo mode

In demo mode a built-in mock provider streams realistic markdown replies, including code blocks. You can also trigger each error state on purpose:

| Type this message | You get |
| --- | --- |
| `/error key` | Invalid API key |
| `/error rate` | Rate limited |
| `/error network` | Network failure |
| `/error server` | Server error |

Debug builds and all tests use the mock provider. Release builds default to the real provider.

---

## 🔑 Connect a real API key

Any API that speaks the OpenAI `chat/completions` streaming format works, including OpenAI, OpenRouter, Groq, Together, and local servers such as Ollama or LM Studio.

**In the app**

1. Open **Settings → AI provider** and choose **OpenAI-compatible**. On first launch you can also tap **Connect** on the welcome screen.
2. Enter the **Base URL**, for example `https://api.openai.com/v1`.
3. Paste your **API key** and tap **Save key**.
4. Choose a **Model** from the list, or type a custom model ID.

**At build time (optional)**

```bash
flutter run \
  --dart-define=ASKWISE_PROVIDER=openai \
  --dart-define=ASKWISE_BASE_URL=https://api.openai.com/v1 \
  --dart-define=ASKWISE_MODEL=gpt-4o-mini
```

> [!IMPORTANT]
> API keys are **never** read from `--dart-define`: that would bake them into the binary. You enter keys at runtime, and they are stored only in platform secure storage (Keychain, Android Keystore, libsecret, or browser storage on the web).

| Define | Values | Default |
| --- | --- | --- |
| `ASKWISE_PROVIDER` | `mock`, `openai` | `mock` in debug builds, `openai` in release |
| `ASKWISE_BASE_URL` | any URL | `https://api.openai.com/v1` |
| `ASKWISE_MODEL` | any model ID | `gpt-4o-mini` |
| `ASKWISE_FF_ATTACHMENTS` | `true`, `false` | `true` (button is a placeholder) |
| `ASKWISE_FF_VOICE` | `true`, `false` | `true` (button is a placeholder) |

---

## 🏛 Architecture

Askwise uses **clean architecture, organized by feature**. Each feature has `data`, `domain` and `presentation` layers, and dependencies point inward only.

```mermaid
flowchart LR
  subgraph P["🎨 Presentation"]
    W["Widgets & screens"] --> C["Riverpod controllers"]
  end

  subgraph D["🧠 Domain (pure Dart)"]
    U["Use cases"] --> R["Repository interfaces"]
    E["Entities · Result&lt;T&gt; · Failure"]
  end

  subgraph DA["💾 Data"]
    RI["Repository implementations"] --> LDS["Drift data sources"]
    RI --> AI["AiProvider"]
    AI --> OAI["OpenAiCompatibleProvider<br/>dio + SSE parser"]
    AI --> MOCK["MockAiProvider"]
    RI --> SS["Secure storage"]
  end

  C --> U
  RI -. implements .-> R
  ROOT["bootstrap.dart<br/>composition root"] -. overrides providers .-> RI
```

**Rules the code follows**

- 🚫 Presentation code never imports data-layer classes.
- 🧩 Widgets hold no business logic; controllers call use cases.
- 📦 Exceptions never cross layers: every boundary returns a sealed `Result<T>` (`Ok` or `Err(Failure)`).
- 🔌 Riverpod is the only dependency-injection mechanism. Domain files declare provider *override points*, and `lib/bootstrap.dart` (`AppGraph`) wires in the real implementations. Tests override the same points with fakes.

<details>
<summary><b>How a streamed reply flows</b></summary>

```mermaid
sequenceDiagram
  participant UI as ChatScreen
  participant C as ChatController
  participant UC as StreamReply
  participant R as ChatRepository
  participant AI as AiProvider

  UI->>C: send(text)
  C->>UC: call(conversationId)
  UC->>R: save user message + placeholder
  UC->>AI: streamCompletion(request, cancelToken)
  loop SSE chunks
    AI-->>UC: delta
    UC-->>C: ReplyDelta (UI updates throttled to 40 ms)
  end
  alt user taps Stop
    UI->>C: stop()
    C->>R: cancel(requestId) → HTTP request aborted
    UC->>R: keep partial text, status = stopped
  else finished
    UC->>R: status = complete
  end
```

</details>

### 🧰 Tech stack

| Concern | Choice |
| --- | --- |
| State & DI | `flutter_riverpod` + `riverpod_annotation` (code generation) |
| Navigation | `go_router` with a stateful shell route |
| Networking | `dio`: retry interceptor with backoff, cancellation, safe logging in debug builds only |
| Streaming | Custom `SseParser` (handles split lines, `[DONE]`, error events) |
| Persistence | `drift` (SQLite; WASM on the web) |
| Secrets | `flutter_secure_storage` |
| Models | `freezed` + `json_serializable` |
| Markdown | `flutter_markdown_plus` + `flutter_highlight` |
| Connectivity | `connectivity_plus` |
| Testing | `flutter_test`, `mocktail`, `fake_async`, Riverpod `ProviderContainer.test` |

---

## 📁 Project structure

```text
lib/
├── main.dart                  # entry point
├── app.dart                   # MaterialApp.router, themes, text-scale clamp
├── bootstrap.dart             # composition root (AppGraph): wires data → domain
├── core/
│   ├── assets/app_assets.dart # asset path placeholders (see below)
│   ├── config/                # Env, feature flags, constants, AiConfig
│   ├── database/              # drift database and tables
│   ├── di/                    # core providers (database, storage, connectivity)
│   ├── error/                 # Result<T>, Failure, exception mapping
│   ├── network/               # dio client, interceptors, retry policy, SSE parser
│   ├── routing/               # router, routes, adaptive shell, transitions
│   ├── storage/               # secure store abstraction
│   ├── theme/                 # design tokens, typography, light/dark themes
│   ├── utils/                 # debouncer, dates, clipboard, haptics, ids
│   └── widgets/               # glass, skeleton, ambient background, state views…
└── features/
    ├── chat/                  # messages, streaming, composer, markdown
    │   ├── data/              #   AI providers, DTOs, local source, repository
    │   ├── domain/            #   entities, repository interface, use cases
    │   └── presentation/      #   controller, screen, widgets
    ├── conversations/         # list, search, rename, delete with undo
    ├── settings/              # theme, provider, base URL, key, model
    └── onboarding/            # first-run welcome flow
test/                          # mirrors lib/; helpers/ holds fakes and mocks
web/                           # includes sqlite3.wasm + drift_worker.js for drift on the web
```

---

## 🧪 Testing

```bash
flutter analyze                                   # strict analysis, zero issues
dart format --output=none --set-exit-if-changed .  # formatting check
flutter test                                      # 170 tests
flutter test --coverage                           # writes coverage/lcov.info
```

| Area | What's covered |
| --- | --- |
| Core | `Result`, exception mapping, SSE parser, retry policy, utilities |
| Domain | Use cases for chat, conversations and settings |
| Data | Repositories with mocked data sources, drift data sources (in-memory database), mock and OpenAI-compatible providers |
| Presentation | Chat controller (send, stop, regenerate, errors), chat screen and conversation list widget tests |

---

## 📦 Building

```bash
flutter build apk --debug          # Android
flutter build web                  # Web (needs web/sqlite3.wasm and web/drift_worker.js, both included)
flutter build linux                # Linux desktop
```

> [!NOTE]
> **Linux desktop** needs the libsecret development package for secure storage: `sudo dnf install libsecret-devel` (Fedora) or `sudo apt install libsecret-1-dev` (Debian/Ubuntu).

---

## 🖼 Optional assets

The app ships **without asset files** and uses system fonts and built-in icons. To brand it, add these files and register them in `pubspec.yaml`. Every path is declared in [`lib/core/assets/app_assets.dart`](lib/core/assets/app_assets.dart).

| Path | Purpose |
| --- | --- |
| `assets/brand/app_icon.png` | App icon (1024×1024) |
| `assets/brand/app_icon_foreground.png` | Android adaptive icon foreground |
| `assets/brand/logo_mark.svg` | Logo mark |
| `assets/brand/splash.png` · `splash_dark.png` | Splash screens |
| `assets/avatars/assistant.png` · `user.png` | Chat avatars |
| `assets/illustrations/empty_conversations.json` | Empty list animation |
| `assets/illustrations/empty_search.json` | No search results |
| `assets/illustrations/empty_chat.json` | New chat |
| `assets/illustrations/offline.json` · `error.json` | Offline and error states |
| `assets/illustrations/onboarding_privacy.json` | Onboarding |
| `assets/fonts/Inter-{Regular,Medium,SemiBold,Bold}.ttf` | UI font |
| `assets/fonts/JetBrainsMono-Regular.ttf` | Code font |

---

## 🗺 Roadmap

- [ ] Image and file attachments (the button exists behind `ASKWISE_FF_ATTACHMENTS`)
- [ ] Voice input (the button exists behind `ASKWISE_FF_VOICE`)
- [ ] Open links in the browser (links are currently copied)
- [ ] Verify iOS and macOS builds

---

<div align="center">

Made with Flutter by **Muhammad Hammas Rasheed**

</div>
