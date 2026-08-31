# 🏛️ Campus AI — Architecture Specification & Compliance

This document explains **how** Campus AI is structured, **why** the layers are
separated, and **when** to prefer a cloud LLM over an on-device model.

---

## 1. Data Flow Diagram

The diagram below traces a single user action from a tap in the UI all the way
to Google's cloud infrastructure and back. Notice that the **Presentation** and
**Core Service** layers never touch each other's concerns — Riverpod is the only
bridge between them.

```
┌───────────────────────────────────────────────────────────────────────────┐
│                            PRESENTATION LAYER                              │
│                                                                           │
│   SplashScreen ──(fade-through)──► DashboardScreen                         │
│         │                                                                 │
│   DashboardScreen ──tap──► ChatScreen / VisionScreen  (ConsumerWidget)    │
│         │                          │                                      │
│         │                 reads / watches                                 │
│         ▼                          ▼                                      │
│   Navigator.push          ref.read(chatProvider.notifier).sendMessage()   │
│                                                                           │
│   Styling/motion: AppTheme · AppBackground · EntranceFade (core/theme)     │
└───────────────────────────────────┬───────────────────────────────────────┘
                                     │  (intent only — no SDK, no HTTP)
                                     ▼
┌───────────────────────────────────────────────────────────────────────────┐
│                        STATE / APPLICATION LAYER                          │
│                                                                           │
│   ChatNotifier   ──►  state = List<ChatMessage>   (append / typing / clear)│
│   VisionNotifier ──►  state = AsyncValue<String>  (loading / data / error) │
│                                     │                                      │
│                             ref.read(geminiServiceProvider)               │
└───────────────────────────────────┬───────────────────────────────────────┘
                                     │  (typed calls: generateText / analyzeImage)
                                     ▼
┌───────────────────────────────────────────────────────────────────────────┐
│                         CORE SERVICE LAYER                                │
│                                                                           │
│   GeminiService                                                           │
│     • GenerativeModel(text)   ── gemini-3.6-flash                          │
│     • GenerativeModel(vision) ── gemini-3.6-flash                          │
│     • try/catch ─► maps 429 / quota / invalid-key ─► GeminiException       │
│     • reads GEMINI_API_KEY from dotenv (.env)                             │
└───────────────────────────────────┬───────────────────────────────────────┘
                                     │  HTTPS (google_generative_ai SDK)
                                     ▼
┌───────────────────────────────────────────────────────────────────────────┐
│                      CLOUD INFRASTRUCTURE (Google)                        │
│                                                                           │
│   Google AI Studio Endpoint ──► Gemini 3.6 Flash (Free Tier)              │
│        ▲                                                                  │
│        └── Over quota? ──► HTTP 429 RESOURCE_EXHAUSTED (safe block)       │
└───────────────────────────────────────────────────────────────────────────┘

Return path: Cloud ─► GeminiService (parsed) ─► Notifier (new state) ─►
             Riverpod rebuild ─► Widget re-render.
```

---

## 2. Cloud LLM vs On-Device Local Models

| Dimension                     | ☁️ Cloud LLM — Google AI Studio (Gemini 3.6 Flash)                    | 📱 On-Device — Gemini Nano                                              | 🖥️ On-Device — Ollama / LLaMA                                            |
|-------------------------------|-----------------------------------------------------------------------|-------------------------------------------------------------------------|---------------------------------------------------------------------------|
| **Latency**                   | Network round-trip (~0.5–3 s); depends on connection, not phone speed | Very low, no network; instant for short prompts                         | Low locally, but large models can be slow on mobile CPUs/GPUs             |
| **Hardware / Battery**        | Near-zero device load; server does the work; minimal battery          | Requires supported flagship silicon (e.g. Tensor/NPU); moderate battery | Heavy RAM/VRAM + CPU/GPU; significant battery + thermal load on mobile    |
| **Implementation Complexity** | Low — one SDK call + API key; no model files to ship                  | Medium — platform channels, device gating, limited availability         | High — model download/quantization, runtime bundling, per-platform builds |
| **Model Capability**          | Highest — large multimodal model (text + vision), frequently updated  | Limited — small model tuned for short, on-device tasks                  | Varies — depends on chosen model size; smaller = weaker reasoning         |
| **Connectivity**              | Requires internet                                                     | Fully offline                                                           | Fully offline                                                             |
| **Cost / Privacy**            | Free tier; data leaves device to Google                               | Free compute; data stays on device                                      | Free compute; data stays on device                                        |
| **Best for**                  | Rich reasoning, vision, always-latest quality (this workshop)         | Quick offline text helpers on supported phones                          | Privacy-first offline experiments / desktops                              |

**Takeaway for this workshop:** the cloud free tier gives students the strongest
model with the simplest code and zero hardware requirements — ideal for a first
AI app.

---

## 3. Code Flow Analysis — Why We Separate Layers

Campus AI deliberately splits **Presentation (UI)**, **State (Notifiers)**, and
**Core Service (GeminiService)**. This is not ceremony — it produces measurable
engineering benefits.

### 3.1 Testability
Because `GeminiService` is the *only* class that imports the network SDK and it
is injected through `geminiServiceProvider`, tests can override that provider
with a fake:

```dart
ProviderScope(
  overrides: [geminiServiceProvider.overrideWithValue(FakeGeminiService())],
  child: const CampusAIApp(),
);
```

`ChatNotifier` and `VisionNotifier` can then be unit-tested with **no real API
key, no network, and no cost** — you assert on state transitions
(`List<ChatMessage>` / `AsyncValue<String>`) directly. If widgets called the SDK
inline (as in a naive `setState` app), none of this would be possible without
hitting the live endpoint.

### 3.2 Readability
Each file has one job:
- **Widgets** describe *what the screen looks like*.
- **Notifiers** describe *how state changes over time*.
- **GeminiService** describes *how we talk to the model*.

A new student can open `chat_screen.dart` and understand the UI without ever
reading networking or error-parsing code. The typing indicator, message
appending, and canvas clearing are expressed as clean list operations rather
than tangled callbacks.

### 3.3 Long-Term Production Readiness
- **Swappable backend:** to route through a company gateway (recommended in
  production), you change **one class** — `GeminiService` — and the entire UI is
  untouched.
- **Centralized error policy:** the 429/quota and invalid-key mapping lives in a
  single place, so every screen gets consistent, safe messaging.
- **Secret isolation:** the API key is read only inside the service from
  `.env`, never hard-coded in widgets, teaching correct credential hygiene.
- **Decoupling via Riverpod:** UI depends on *providers*, not concrete
  implementations, so features scale horizontally without cross-contamination.

```
Naive app:  Widget ──► SDK ──► Network   (untestable, leaks keys, hard to change)
Campus AI:  Widget ──► Provider ──► Notifier ──► Service ──► Network
                       (mockable)   (testable)  (swappable) (isolated)
```

This layering is what turns a demo into a maintainable, production-ready app.

---

## 4. UI Composition & Motion Layer

All visual polish lives in a single shared module, `lib/core/theme/app_theme.dart`,
so screens stay focused on content while presentation stays consistent and
re-themeable. It uses **only the Flutter SDK** — no animation or styling packages.

| Component                          | Responsibility                                                                 |
|------------------------------------|--------------------------------------------------------------------------------|
| `AppTheme.dark`                    | Single Material 3 dark theme (indigo seed, transparent scaffolds, card styles). |
| `AppBackground`                    | Paints the shared gradient behind every screen.                                 |
| `FadeThroughPageTransitionsBuilder`| App-wide fade + slide page transitions, wired via `pageTransitionsTheme`.       |
| `EntranceFade`                     | Reusable fade/slide-in with optional delay for staggered list animations.       |
| `SplashScreen`                     | Animated launch (scaling glow logo + rising wordmark) → fades into dashboard.    |

**Why isolate this?** The same three benefits from Section 3 apply to UI:
- **Readability** — screens describe layout; motion/theme details are elsewhere.
- **Consistency** — one gradient, one transition curve, one card shape everywhere.
- **Re-skinnable** — change `AppTheme` once and every screen updates; no widget
  edits required.

---

## 5. Secret Isolation Across Git

The layered design keeps credentials safe even in a shared repository:

```
.env.example  ──(committed)──►  placeholder only, safe to share
.env          ──(git-ignored)─►  each user's real key, never leaves their machine
dotenv.load() ──►  geminiServiceProvider  ──►  GeminiService (only reader of the key)
```

Because the key is read **only** inside `GeminiService` from `.env`, and `.env`
is blocked by `.gitignore`, `git push` can never leak a key. A new collaborator
clones the repo and supplies their **own** key via `cp .env.example .env` — no
secret is ever transmitted. See the README "Git Setup" section for the full flow.
