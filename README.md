<div align="center">

# 🚀 NextPath AI

### AI-Powered Career Guidance System

[![Flutter](https://img.shields.io/badge/Flutter-3.12+-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.12+-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Firebase](https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=black)](https://firebase.google.com)
[![Groq](https://img.shields.io/badge/Groq_API-LLaMA_3.3_70B-F55036?style=for-the-badge)](https://groq.com)
[![License](https://img.shields.io/badge/License-Educational-green?style=for-the-badge)](#license)

**NextPath AI** is a production-ready Flutter Web application that delivers **AI-driven career guidance**, personalized recommendations, skill gap analysis, resume review, mock interviews, and much more — all powered by the **Groq API** with the **LLaMA 3.3 70B Versatile** model.

[Getting Started](#-getting-started) •
[Features](#-features) •
[Tech Stack](#%EF%B8%8F-technology-stack) •
[Architecture](#-architecture) •
[Contributing](#-contributing)

</div>

---

## 📋 Table of Contents

- [Features](#-features)
- [Technology Stack](#%EF%B8%8F-technology-stack)
- [Architecture](#-architecture)
- [Getting Started](#-getting-started)
- [Project Structure](#-project-structure)
- [Environment Variables](#-environment-variables)
- [Available Scripts](#-available-scripts)
- [Demo Credentials](#-demo-credentials)
- [Screenshots](#-screenshots)
- [Roadmap](#-roadmap)
- [Contributing](#-contributing)
- [Security](#-security)
- [License](#-license)
- [Acknowledgements](#-acknowledgements)

---

## ✨ Features

### 🤖 AI-Powered Features (16 Modules)

| # | Module | Description |
|---|--------|-------------|
| 1 | **Career Assessment** | Analyze education, marks, skills, interests & personality to generate a personality summary, strengths/weaknesses, and top career domains |
| 2 | **Career Recommendations** | Personalized top 5 career recommendations with match %, future scope, salary range & learning paths |
| 3 | **Career Details** | Deep-dive into any career — daily responsibilities, required skills, education, growth trajectory, pros/cons |
| 4 | **College Recommendations** | Smart college suggestions based on career goals, budget, location & entrance exam scores |
| 5 | **Course Recommendations** | Curated beginner → intermediate → advanced courses, certifications & free/paid resources |
| 6 | **Skill Gap Analysis** | Identify missing skills and prioritize learning for your target career |
| 7 | **Learning Roadmap** | Weekly/monthly roadmap with projects, practice plans & interview preparation |
| 8 | **Resume Analyzer** | ATS compatibility scoring, missing skill detection & actionable improvement suggestions |
| 9 | **Mock Interview** | AI-generated interview questions with model answers, scoring & feedback |
| 10 | **Career Chatbot** | Conversational AI assistant for real-time career guidance queries |
| 11 | **Personality Analysis** | Personality, learning, communication & leadership style analysis with best career matches |
| 12 | **Future Career Trends** | Predict careers in demand, jobs outlook for 2030 & emerging skills |
| 13 | **Career Comparison** | Side-by-side comparison of two careers on salary, growth, skills, demand & difficulty |
| 14 | **Scholarship Recommendations** | Find relevant scholarships based on your profile |
| 15 | **Daily Career Tip** | Personalized daily career tips tailored to your goals |
| 16 | **Career Report** | Complete downloadable PDF career report |

### 🔐 Core Platform Features

- 🔑 **Authentication** — Email/password & Google Sign-In via Firebase Auth
- 👤 **Profile Management** — Create & update your career profile
- 📌 **Saved Careers & Bookmarks** — Save and revisit career paths
- 💬 **Chat History** — Persistent conversation history with the AI chatbot
- 📈 **Learning Progress Tracking** — Track your skill development journey
- 📱 **Responsive Design** — Material Design 3 UI optimized for all screen sizes
- 📄 **PDF Generation** — Export career reports as downloadable PDFs

---

## 🛠️ Technology Stack

### Frontend

| Technology | Version | Purpose |
|------------|---------|---------|
| [Flutter](https://flutter.dev) | `≥ 3.12.1` | Cross-platform UI framework |
| [Dart](https://dart.dev) | `≥ 3.12.1` | Programming language |
| [Material Design 3](https://m3.material.io) | Latest | Design system & theming |
| [Provider](https://pub.dev/packages/provider) | `^6.1.2` | State management |
| [GoRouter](https://pub.dev/packages/go_router) | `^14.6.2` | Declarative routing & navigation |
| [Material Symbols Icons](https://pub.dev/packages/material_symbols_icons) | `^4.2786.0` | Extended icon set |

### Backend & Services

| Technology | Version | Purpose |
|------------|---------|---------|
| [Firebase Auth](https://pub.dev/packages/firebase_auth) | `^5.3.4` | User authentication |
| [Cloud Firestore](https://pub.dev/packages/cloud_firestore) | `^5.6.2` | NoSQL cloud database |
| [Firebase Storage](https://pub.dev/packages/firebase_storage) | `^12.4.2` | File storage (resumes, etc.) |
| [Google Sign-In](https://pub.dev/packages/google_sign_in) | `^6.2.2` | OAuth 2.0 social login |
| [Groq API](https://groq.com) | LLaMA 3.3 70B | Primary AI/LLM engine |

### Networking & Data

| Technology | Version | Purpose |
|------------|---------|---------|
| [Dio](https://pub.dev/packages/dio) | `^5.7.0` | HTTP client for API calls |
| [flutter_dotenv](https://pub.dev/packages/flutter_dotenv) | `^5.2.1` | Environment variable management |
| [json_annotation](https://pub.dev/packages/json_annotation) | `^4.9.0` | JSON serialization annotations |
| [json_serializable](https://pub.dev/packages/json_serializable) | `^6.9.0` | Code-gen for JSON models |
| [uuid](https://pub.dev/packages/uuid) | `^4.5.1` | Unique ID generation |
| [intl](https://pub.dev/packages/intl) | `^0.19.0` | Internationalization & date formatting |

### PDF & Document Generation

| Technology | Version | Purpose |
|------------|---------|---------|
| [pdf](https://pub.dev/packages/pdf) | `^3.11.1` | PDF document creation |
| [printing](https://pub.dev/packages/printing) | `^5.14.0` | Print & share PDFs |
| [universal_html](https://pub.dev/packages/universal_html) | `^2.2.4` | Cross-platform HTML utilities |

### Dev Dependencies

| Technology | Version | Purpose |
|------------|---------|---------|
| [flutter_lints](https://pub.dev/packages/flutter_lints) | `^6.0.0` | Recommended lint rules |
| [build_runner](https://pub.dev/packages/build_runner) | `^2.4.13` | Code generation runner |
| [json_serializable](https://pub.dev/packages/json_serializable) | `^6.9.0` | JSON model code generation |

---

## 🏗 Architecture

NextPath AI follows **Clean Architecture** principles with a clear separation of concerns:

```
┌─────────────────────────────────────────────────────────┐
│                    Presentation Layer                    │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐  ┌────────┐  │
│  │  Pages   │  │ Widgets  │  │ Providers│  │ Router │  │
│  └────┬─────┘  └────┬─────┘  └────┬─────┘  └───┬────┘  │
│       │              │             │             │       │
├───────┼──────────────┼─────────────┼─────────────┼───────┤
│       │         Business Logic Layer             │       │
│  ┌────┴──────────────┴─────────────┴─────────────┴────┐  │
│  │               Services & Repositories              │  │
│  │  ┌─────────────┐ ┌──────────────┐ ┌─────────────┐  │  │
│  │  │GroqService  │ │FirebaseService│ │PromptService│  │  │
│  │  └──────┬──────┘ └──────┬───────┘ └──────┬──────┘  │  │
│  └─────────┼───────────────┼────────────────┼─────────┘  │
│            │               │                │            │
├────────────┼───────────────┼────────────────┼────────────┤
│            │          Data Layer             │            │
│  ┌─────────┴───────────────┴────────────────┴─────────┐  │
│  │                External Services                    │  │
│  │  ┌──────────┐  ┌───────────┐  ┌──────────────────┐  │  │
│  │  │ Groq API │  │ Firebase  │  │ Google Auth      │  │  │
│  │  │ (LLaMA)  │  │ Firestore │  │ (OAuth 2.0)      │  │  │
│  │  └──────────┘  └───────────┘  └──────────────────┘  │  │
│  └─────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────┘
```

### Design Patterns Used

| Pattern | Implementation |
|---------|---------------|
| **Provider Pattern** | State management via `ChangeNotifier` + `Provider` |
| **Repository Pattern** | Data access abstraction layer |
| **Service Layer** | Business logic encapsulation (`GroqService`, `FirebaseService`, `PromptService`) |
| **Declarative Routing** | `GoRouter` for type-safe, declarative navigation |
| **Environment Config** | `.env` file for secrets via `flutter_dotenv` |

---

## 🚀 Getting Started

### Prerequisites

Ensure you have the following installed:

| Requirement | Minimum Version | Installation Guide |
|-------------|----------------|-------------------|
| Flutter SDK | `≥ 3.12.1` | [Install Flutter](https://docs.flutter.dev/get-started/install) |
| Dart SDK | `≥ 3.12.1` | Bundled with Flutter |
| Chrome | Latest | For web development |
| Groq API Key | — | [Get API Key](https://console.groq.com) |
| Firebase Project | — | [Firebase Console](https://console.firebase.google.com) *(optional for demo)* |

### Installation

```bash
# 1. Clone the repository
git clone https://github.com/your-username/career_navigator.git
cd career_navigator

# 2. Install Flutter dependencies
flutter pub get

# 3. Create environment file
#    Create an `env.txt` file in the project root:
echo "GROQ_API_KEY=your_groq_api_key_here" > env.txt

# 4. (Optional) Generate JSON serialization code
flutter pub run build_runner build --delete-conflicting-outputs

# 5. Run the app in Chrome
flutter run -d chrome
```

### Firebase Setup (Optional)

> **Note:** The app includes demo mode for testing without Firebase. For full functionality:

1. Create a new Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Enable **Authentication** (Email/Password + Google Sign-In)
3. Enable **Cloud Firestore**
4. Enable **Firebase Storage**
5. Run `flutterfire configure` to generate `firebase_options.dart`
6. Replace the existing `lib/firebase_options.dart` with your generated file

---

## 📁 Project Structure

```
career_navigator/
│
├── lib/
│   ├── main.dart                   # App entry point & Firebase initialization
│   ├── firebase_options.dart       # Firebase configuration (auto-generated)
│   │
│   ├── config/                     # App configuration
│   │   ├── app_config.dart         # App-wide settings & constants
│   │   └── app_router.dart         # GoRouter route definitions
│   │
│   ├── core/                       # Core utilities
│   │   └── app_utils.dart          # Shared utility functions
│   │
│   ├── services/                   # Business logic & API integration
│   │   ├── groq_service.dart       # Groq API client (LLaMA 3.3 70B)
│   │   ├── firebase_service.dart   # Firebase Auth & Firestore operations
│   │   └── prompt_service.dart     # AI prompt templates & engineering
│   │
│   ├── models/                     # Data models & entities
│   ├── repositories/               # Data access layer
│   ├── features/                   # Feature-specific modules
│   │
│   ├── providers/                  # State management
│   │   ├── auth_provider.dart      # Authentication state
│   │   └── career_provider.dart    # Career data & AI response state
│   │
│   ├── widgets/                    # Reusable UI components
│   │   └── page_footer.dart        # Shared footer widget
│   │
│   ├── landing_page.dart           # Marketing landing page
│   ├── auth_page.dart              # Login & registration
│   ├── portal_layout.dart          # Authenticated app shell/layout
│   ├── dashboard_page.dart         # Main dashboard
│   ├── assessment_page.dart        # Career assessment wizard
│   ├── colleges_page.dart          # College recommendations
│   ├── path_page.dart              # Learning path & roadmap
│   ├── chatbot_page.dart           # AI career chatbot
│   ├── interview_page.dart         # Mock interview simulator
│   ├── resume_page.dart            # Resume analyzer
│   ├── insights_page.dart          # Career trends & insights
│   ├── scholarships_page.dart      # Scholarship finder
│   └── settings_page.dart          # User settings & profile
│
├── android/                        # Android platform files
├── ios/                            # iOS platform files
├── web/                            # Web platform files
├── linux/                          # Linux platform files
├── macos/                          # macOS platform files
├── windows/                        # Windows platform files
├── test/                           # Unit & widget tests
│
├── pubspec.yaml                    # Flutter dependencies & config
├── pubspec.lock                    # Locked dependency versions
├── analysis_options.yaml           # Dart analyzer & lint rules
├── env.txt                         # Environment variables (⚠️ DO NOT COMMIT)
└── README.md                       # This file
```

---

## 🔐 Environment Variables

Create an `env.txt` file in the project root with the following variables:

| Variable | Required | Description |
|----------|----------|-------------|
| `GROQ_API_KEY` | ✅ Yes | Your Groq API key for AI features |

```env
GROQ_API_KEY=gsk_xxxxxxxxxxxxxxxxxxxxxxxxxxxx
```

> ⚠️ **Important:** Never commit your `env.txt` file to version control. Ensure it is listed in `.gitignore`.

---

## 📜 Available Scripts

| Command | Description |
|---------|-------------|
| `flutter pub get` | Install all dependencies |
| `flutter run -d chrome` | Run the app in Chrome (debug mode) |
| `flutter build web` | Build production web bundle |
| `flutter pub run build_runner build` | Generate JSON serialization code |
| `flutter pub run build_runner build --delete-conflicting-outputs` | Regenerate code (resolve conflicts) |
| `flutter test` | Run unit & widget tests |
| `flutter analyze` | Run static analysis |
| `flutter clean` | Clean build artifacts |

---

## 🔑 Demo Credentials

For testing without Firebase setup, use the built-in demo mode:

| Field | Value |
|-------|-------|
| **Email** | `demo@nextpath.ai` |
| **Password** | `demo1234` |

> **Note:** Demo mode provides simulated authentication. All AI features work fully with a valid Groq API key.

---

## 📸 Screenshots

> *Screenshots coming soon — contributions welcome!*

<!-- Add screenshots here when available -->
<!-- ![Dashboard](screenshots/dashboard.png) -->
<!-- ![Assessment](screenshots/assessment.png) -->
<!-- ![Chatbot](screenshots/chatbot.png) -->

---

## 🗺 Roadmap

- [x] AI Career Assessment & Recommendations
- [x] AI Resume Analyzer
- [x] AI Mock Interview
- [x] AI Career Chatbot
- [x] PDF Report Generation
- [x] Firebase Authentication & Data Persistence
- [x] Google Sign-In
- [ ] Multi-language support (i18n)
- [ ] Dark / Light theme toggle
- [ ] Push notifications for daily tips
- [ ] Mobile app (Android & iOS) deployment
- [ ] Admin dashboard for analytics
- [ ] Integration with LinkedIn API
- [ ] Community forum for peer guidance

---

## 🤝 Contributing

Contributions are welcome! Here's how you can help:

1. **Fork** the repository
2. **Create** your feature branch:
   ```bash
   git checkout -b feature/amazing-feature
   ```
3. **Commit** your changes:
   ```bash
   git commit -m "feat: add amazing feature"
   ```
4. **Push** to the branch:
   ```bash
   git push origin feature/amazing-feature
   ```
5. **Open** a Pull Request

### Commit Convention

This project follows [Conventional Commits](https://www.conventionalcommits.org/):

| Prefix | Description |
|--------|-------------|
| `feat:` | New feature |
| `fix:` | Bug fix |
| `docs:` | Documentation changes |
| `style:` | Code formatting (no logic change) |
| `refactor:` | Code refactoring |
| `test:` | Adding or updating tests |
| `chore:` | Maintenance tasks |

---

## 🔒 Security

- **Never** hardcode API keys or secrets in source code
- Keep `env.txt` in `.gitignore` at all times
- All AI responses are generated dynamically — no hardcoded recommendations
- Firebase Security Rules should be configured for production deployments
- Review [Firebase Security Checklist](https://firebase.google.com/support/guides/security-checklist) before deploying

---

## 📄 License

This project is created for **educational and demonstration purposes**.

---

## 🙏 Acknowledgements

- [Flutter](https://flutter.dev) — Beautiful native apps in record time
- [Firebase](https://firebase.google.com) — App development platform by Google
- [Groq](https://groq.com) — Ultra-fast AI inference engine
- [Meta LLaMA 3.3](https://ai.meta.com/llama/) — Open-source large language model
- [Material Design 3](https://m3.material.io) — Google's design system
- [pub.dev](https://pub.dev) — Dart & Flutter package ecosystem

---

## 👨‍💻 Author

**Vinay Bhogal**

- GitHub: [@Vinay-ops](https://github.com/Vinay-ops)

---

<div align="center">

**Built with ❤️ by Vinay Bhogal using Flutter & AI**

⭐ Star this repo if you found it helpful!

</div>
