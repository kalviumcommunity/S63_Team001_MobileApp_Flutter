# CommunitySpace 🏘️

> Real-time shared space occupancy & booking app for housing communities.  
> Built with **Flutter** + **Firebase**.

---

## 📁 Documentation Files

| File | Description |
|------|-------------|
| `00_VIBE_CODING_PROMPT.md` | Complete AI IDE prompt to scaffold the full project |
| `01_HLD.md` | High Level Design — architecture, modules, data flow |
| `02_LLD.md` | Low Level Design — models, repositories, providers, widgets |
| `03_SYSTEM_DESIGN.md` | System Design — scalability, real-time flow, transactions |

---

## 🚀 Quick Start

### Step 1 — Vibe Code It
1. Open **Cursor**, **Windsurf**, or **VS Code + Copilot**
2. Open `00_VIBE_CODING_PROMPT.md`
3. Paste the master prompt into the AI chat
4. Let it scaffold the full Flutter project

### Step 2 — Firebase Setup
1. Go to [console.firebase.google.com](https://console.firebase.google.com)
2. Create a new project: `CommunitySpace`
3. Add Android app with package name: `com.yourcompany.communityspace`
4. Download `google-services.json` → place in `android/app/`
5. Enable **Authentication** → Email/Password
6. Enable **Cloud Firestore** → Start in test mode
7. Enable **Firebase Storage**
8. Enable **Cloud Messaging**
9. Run: `flutterfire configure` in your project root

### Step 3 — Run in Android Studio
1. Open the generated Flutter project folder in **Android Studio**
2. Wait for Gradle sync
3. Start an emulator or connect a physical Android device
4. Hit **Run ▶**

---

## 🏗️ Architecture at a Glance

```
UI Screens
    ↕ Provider (State)
    ↕ Repository (Data)
    ↕ Firebase SDK
Firebase (Firestore + Auth + FCM + Storage)
```

---

## 👥 User Roles

| Role     | Permissions                                          |
|----------|------------------------------------------------------|
| Resident | View spaces, book slots, check in/out                |
| Admin    | All resident permissions + manage spaces + analytics |
| Security | Check in/out residents at entry (future scope)       |

---

## 🛠️ Tech Stack

- **Flutter** — UI framework
- **Firebase Auth** — Authentication
- **Cloud Firestore** — Real-time database
- **Firebase Cloud Messaging** — Push notifications
- **Firebase Storage** — Space images
- **Provider** — State management
- **go_router** — Navigation
- **fl_chart** — Occupancy charts

---

## 📬 Follow-Up AI Prompts

After the base scaffold is generated, use these follow-up prompts in your AI IDE:

**Add charts:**
> "Add fl_chart bar chart to SpaceDetailScreen showing hourly occupancy from Firestore subcollection hourlyStats"

**Add notifications:**
> "Implement Firebase Cloud Messaging in main.dart with foreground local notifications and background tap navigation"

**Add admin analytics:**
> "Build admin analytics screen with weekly booking line chart, popular spaces pie chart, using fl_chart"
