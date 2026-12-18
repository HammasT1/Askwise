<a id="top"></a>

<div align="center">

<img src="docs/banner.svg" alt="Askwise: ask anything, think clearly" width="100%">

<br>

### A fast, private, cross-platform AI chat app built with Flutter

Streams replies from any OpenAI-compatible API, keeps every conversation on your device,<br>
and runs out of the box in demo mode, no API key needed.

<br>

<a href="https://github.com/HammasT1/Askwise/releases/latest"><img src="https://img.shields.io/badge/Download%20APK-Android-3DDC84?style=for-the-badge&logo=android&logoColor=white" alt="Download the Android APK"></a>
&nbsp;
<a href="#-quick-start"><img src="https://img.shields.io/badge/Run%20from%20source-Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Run from source"></a>

<br><br>

[![CI](https://github.com/HammasT1/Askwise/actions/workflows/ci.yml/badge.svg)](https://github.com/HammasT1/Askwise/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/HammasT1/Askwise?color=5B4BEA&label=release)](https://github.com/HammasT1/Askwise/releases/latest)
![Tests](https://img.shields.io/badge/tests-202%20passing-2EA44F)
![Coverage](https://img.shields.io/badge/coverage%20%28domain%20%2B%20data%29-96%25-2EA44F)
![Platforms](https://img.shields.io/badge/platforms-Android%20·%20iOS%20·%20Web%20·%20Desktop-9333EA)

<br>

<b>
<a href="#-features">Features</a> &nbsp;•&nbsp;
<a href="#-screenshots">Screenshots</a> &nbsp;•&nbsp;
<a href="#-quick-start">Quick start</a> &nbsp;•&nbsp;
<a href="#-connect-a-real-api-key">Connect a key</a> &nbsp;•&nbsp;
<a href="#-architecture">Architecture</a> &nbsp;•&nbsp;
<a href="#-testing">Testing</a>
</b>

<br><br>

<img src="docs/screenshots/desktop_dark.png" alt="Askwise on a wide screen, dark theme: conversation list beside a chat with a highlighted Dart code block" width="92%">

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
- **Personas and custom instructions** for each chat, sent as the system prompt
- **Model picker for each chat**, listed from your provider, with your settings model as the default

</td>
<td width="50%" valign="top">

### 🗂 Conversations
- Create, continue, rename and search
- Delete with an **Undo** snackbar
- Titles generated automatically from the first message
- Everything is stored locally in SQLite (drift)
- Export a chat as Markdown (file or clipboard)
- **Backup and restore** every chat to a JSON file. Your API key is never included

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

<div align="right"><a href="#top">⬆ back to top</a></div>

---

## 📸 Screenshots

<div align="center">

<table>
<tr>
<td align="center" width="25%"><img src="docs/screenshots/onboarding.png" alt="Welcome screen" width="200"><br><sub><b>Welcome</b><br>connect a key or try the demo</sub></td>
<td align="center" width="25%"><img src="docs/screenshots/chats.png" alt="Conversation list" width="200"><br><sub><b>Conversations</b><br>search, rename, undo delete</sub></td>
<td align="center" width="25%"><img src="docs/screenshots/chat_light.png" alt="Chat with a highlighted code block, light theme" width="200"><br><sub><b>Code blocks</b><br>highlighting and one-tap copy</sub></td>
<td align="center" width="25%"><img src="docs/screenshots/chat_dark.png" alt="Chat with a markdown table, dark theme" width="200"><br><sub><b>Dark theme</b><br>full markdown, tables included</sub></td>
</tr>
</table>

<img src="docs/screenshots/desktop_light.png" alt="Askwise on a wide screen, light theme" width="92%">
<br>
<sub>Tablets, desktop and web get a two-pane layout with a navigation rail.</sub>

</div>

---: | :---: | :---: |
| ![Chat, light theme](docs/screenshots/chat_light.png) | ![Chat, dark theme](docs/screenshots/chat_dark.png) | ![Two-pane layout](docs/screenshots/two_pane.png) |
| **Onboarding** | **Code blocks** | **Settings** |
| ![Onboarding](docs/screenshots/onboarding.png) | ![Code block](docs/screenshots/code_block.png) | ![Settings](docs/screenshots/settings.png) |

<div align="right"><a href="#top">⬆ back to top</a></div>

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

<div align="right"><a href="#top">⬆ back to top</a></div>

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

<div align="right"><a href="#top">⬆ back to top</a></div>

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

<p>
<img src="https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter">
<img src="https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white" alt="Dart">
<img src="https://img.shields.io/badge/Riverpod-5B4BEA?style=flat-square" alt="Riverpod">
<img src="https://img.shields.io/badge/go__router-02569B?style=flat-square" alt="go_router">
<img src="https://img.shields.io/badge/dio-0175C2?style=flat-square" alt="dio">
<img src="https://img.shields.io/badge/SQLite%20·%20drift-003B57?style=flat-square&logo=sqlite&logoColor=white" alt="SQLite with drift">
<img src="https://img.shields.io/badge/GitHub%20Actions-2088FF?style=flat-square&logo=githubactions&logoColor=white" alt="GitHub Actions">
</p>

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

<div align="right"><a href="#top">⬆ back to top</a></div>

---

## 📁 Project structure

<details>
<summary><b>Show the folder tree</b></summary>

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

</details>

<div align="right"><a href="#top">⬆ back to top</a></div>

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

<div align="right"><a href="#top">⬆ back to top</a></div>

---

## 📦 Building

```bash
flutter build apk --debug          # Android
flutter build web                  # Web (needs web/sqlite3.wasm and web/drift_worker.js, both included)
flutter build linux                # Linux desktop
```

> [!NOTE]
> **Linux desktop** needs the libsecret development package for secure storage: `sudo dnf install libsecret-devel` (Fedora) or `sudo apt install libsecret-1-dev` (Debian/Ubuntu).

<div align="right"><a href="#top">⬆ back to top</a></div>

---

## 🖼 Optional assets

The app ships **without asset files** and uses system fonts and built-in icons. To brand it, add these files and register them in `pubspec.yaml`. Every path is declared in [`lib/core/assets/app_assets.dart`](lib/core/assets/app_assets.dart).

<details>
<summary><b>Show the asset list</b></summary>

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

</details>

<div align="right"><a href="#top">⬆ back to top</a></div>

---

## 🗺 Roadmap

- [ ] Image and file attachments (the button exists behind `ASKWISE_FF_ATTACHMENTS`)
- [ ] Voice input (the button exists behind `ASKWISE_FF_VOICE`)
- [ ] Open links in the browser (links are currently copied)
- [ ] Verify iOS and macOS builds

---

<div align="center">

**If Askwise is useful to you, consider giving it a ⭐**

Made with 💜 and Flutter by **Muhammad Hammas Rasheed**

</div>
