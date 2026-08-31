# 🎓 Campus AI — Free-Tier Flutter + Gemini Workshop

Campus AI is a production-grade Flutter app built on **Clean Architecture** and
**Riverpod**. It talks to Google's **Gemini 3.6 Flash** model using the
**100% free** Google AI Studio tier — **no billing, no credit card, no charges.**

Highlights:
- 🎬 Animated **splash screen** with a fluid fade-through into the dashboard.
- 🎨 Centralized **Material 3 dark theme** with a shared gradient background and
  staggered entrance animations (100% Flutter SDK — no extra packages).
- 🧱 Clean, layered architecture (Presentation → State → Core Service).

> If you ever hit the free limit, the API key simply returns an **HTTP 429**
> ("quota exceeded") and the app shows a friendly "try again in a minute"
> message. It is **impossible to be billed**, because no payment method is ever
> attached.

---

## 🛡️ Part 1 — The "Zero Cost Policy" Safety Guide

You will use **Google AI Studio**, which is different from the paid Google Cloud
Console. AI Studio gives every Google account a **free Gemini API key** with a
generous daily quota and **no billing setup**.

### Step-by-step: get your FREE key (no billing info)

1. **Open Google AI Studio**
   Go to 👉 <https://aistudio.google.com/app/apikey>
   Sign in with any normal Google (Gmail) account.

2. **Create the key**
   - Click **“Create API key”**.
   - Choose **“Create API key in new project”** (this auto-creates a free
     project for you).
   - AI Studio generates a key that starts with `AIza...`.

3. **Notice what is NOT asked**
   You are **never** asked for:
   - ❌ A credit card
   - ❌ A billing address
   - ❌ A Cloud billing account

4. **Copy the key**
   Click the copy icon. You'll paste it into your `.env` file in Part 2.

### Why it is *physically impossible* to be charged 💸

| Safety layer                 | What it does                                                                                                              |
|------------------------------|---------------------------------------------------------------------------------------------------------------------------|
| **No billing account**       | Charges can only be applied to a linked billing account. You never create one, so there is nothing to charge.             |
| **Free-tier quota**          | The key is capped at the free request-per-minute / per-day limits for Gemini 3.6 Flash.                                   |
| **HTTP 429 auto-block**      | When the quota is reached, the API returns `429 RESOURCE_EXHAUSTED` and **rejects** the request instead of upgrading you. |
| **Explicit opt-in for paid** | Paid usage requires *manually* enabling billing in Google Cloud — something this workshop never does.                     |

```
Request over quota ─► Gemini API ─► HTTP 429 (blocked) ─► "Try again soon"
                                      (NOT a bill 🎉)
```

The app already catches this case for you — see
`lib/core/services/gemini_service.dart`.

---

## ⚙️ Part 2 — Installation & Run

### Prerequisites
- Flutter SDK (Dart `^3.12.1`) — check with `flutter doctor`
- Git
- An emulator or a physical device

### 1. Get the code

If you are cloning a shared repository (see [Part 3](#-part-3--git-setup-clone-push--onboard-a-new-user)):

```bash
git clone https://github.com/<your-org>/campus_ai.git
cd campus_ai
```

### 2. Map your environment (`.env`)

The real `.env` is **never** committed, so every new user creates their own from
the template. Copy it and paste your key from Part 1:

```bash
cp .env.example .env
```

Open the new `.env` file and replace the placeholder:

```dotenv
GEMINI_API_KEY=AIzaSyXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX
```

> 🔐 `.env` is listed in `.gitignore`, so your key is **never** committed.

### 3. Fetch dependencies

```bash
flutter pub get
```

### 4. Run the app

```bash
flutter run
```

The app opens on the animated splash screen, then lands on the dashboard. Pick
**Campus Buddy** to chat, or **Smart Scanner** to analyze an image. Done! 🚀

---

## 🔁 Part 3 — Git Setup: Clone, Push & Onboard a New User

This project is safe to push publicly: the `.gitignore` blocks `.env`, build
outputs, and IDE files, so **no secret keys ever leave your machine**.

### A. First-time push (repository owner)

```bash
# from the project root
git init                       # if not already a repo
git add .
git commit -m "Initial commit: Campus AI"
git branch -M main
git remote add origin https://github.com/<your-org>/campus_ai.git
git push -u origin main
```

> ✅ Before your first push, confirm your key is safe:
> `git status` should **not** list `.env`. If it does, it is not being ignored —
> stop and check `.gitignore`.

### B. New user: pull & set up from scratch

Another student who wants to run the app does exactly this:

```bash
# 1. Clone the repo
git clone https://github.com/<your-org>/campus_ai.git
cd campus_ai

# 2. Create their OWN .env from the template (keys are personal, never shared)
cp .env.example .env
#    → open .env and paste their free Gemini key (see Part 1)

# 3. Install dependencies
flutter pub get

# 4. Run
flutter run
```

> ℹ️ Each user needs their **own** free key from Google AI Studio. Never share
> or commit a key — that is why only `.env.example` (a placeholder) is tracked.

### C. Keeping up to date (existing clone)

```bash
git pull origin main     # fetch the latest changes
flutter pub get          # sync dependencies if pubspec.yaml changed
flutter run
```

Your local `.env` is untouched by `git pull` because it is ignored — your key
stays put across every update.

### D. Contributing changes back

```bash
git checkout -b feature/my-change   # work on a branch
# ...make edits...
git add .
git commit -m "Describe your change"
git push -u origin feature/my-change
#    → open a Pull Request on GitHub
```

---

## 🗂️ Project Structure (Clean Architecture)

```
campus_ai/
├── .env.example                     # Safe template (committed)
├── .env                             # Your real key (git-ignored)
├── pubspec.yaml
├── docs/
│   ├── README.md                    # This guide
│   └── architecture.md              # Data-flow diagram & design rationale
└── lib/
    ├── main.dart                    # Entry point: loads .env + ProviderScope
    ├── core/
    │   ├── services/
    │   │   └── gemini_service.dart   # Isolated Gemini gateway + provider
    │   └── theme/
    │       └── app_theme.dart        # Theme, gradient bg, fluid transitions
    └── features/
        ├── splash/
        │   └── presentation/
        │       └── splash_screen.dart
        ├── dashboard/
        │   └── presentation/
        │       └── dashboard_screen.dart
        └── ai_assistant/
            ├── data/
            │   └── models/
            │       └── chat_message.dart
            └── presentation/
                ├── providers/
                │   └── ai_provider.dart        # ChatNotifier + VisionNotifier
                └── screens/
                    ├── chat_screen.dart
                    └── vision_screen.dart
```

See [architecture.md](architecture.md) for the full data-flow diagram and design
rationale.

---

## 🧩 Features

| Feature       | Type   | Description                        |
|---------------|--------|------------------------------------|
| Campus Buddy  | Chat   | General Q&A and brainstorming      |
| Smart Scanner | Vision | Analyze diagrams, circuits & notes |
| Code Helper   | Chat   | Debug and explain code             |
| Essay Outline | Chat   | Structure essays & reports         |
| Event Finder  | Chat   | Plan and discover activities       |
| Study Planner | Chat   | Build revision schedules           |

---

## 🧯 Troubleshooting

| Message                                | Fix                                                                |
|----------------------------------------|--------------------------------------------------------------------|
| *"GEMINI_API_KEY is not configured"*   | You skipped `.env`. Run `cp .env.example .env` and paste your key. |
| *"Invalid or missing API key"*         | The key was mistyped. Re-copy it from AI Studio.                   |
| *"Free-tier limit reached (HTTP 429)"* | You're being rate-limited (not billed!). Wait ~60 seconds.         |
| `.env` shows up in `git status`        | It is not being ignored — check `.gitignore` before committing.    |
| Missing assets / `.env` not found      | Ensure `.env` exists and `assets: - .env` is in `pubspec.yaml`.    |
