# NextPath AI - AI-Powered Career Guidance System

A production-ready Flutter Web application that provides AI-driven career guidance, personalized recommendations, skill gap analysis, and more using the Groq API.

## Features

### AI-Driven Features
- **AI Career Assessment**: Analyze your profile (education, marks, skills, interests, personality) to get personality summary, strengths/weaknesses, and top career domains
- **AI Career Recommendations**: Get personalized top 5 career recommendations with match percentage, future scope, salary range, and learning paths
- **AI Career Details**: Detailed information about any career (daily responsibilities, required skills/education, growth, pros/cons, etc.)
- **AI College Recommendations**: Suggest colleges based on career goals, budget, location, and entrance exam
- **AI Course Recommendations**: Find beginner/intermediate/advanced courses, certifications, free/paid resources
- **AI Skill Gap Analysis**: Identify missing skills and learning priorities for target career
- **AI Learning Roadmap**: Weekly/monthly roadmap, projects, practice plans, interview prep
- **AI Resume Analyzer**: Analyze resume for ATS compatibility, missing skills, and improvement suggestions
- **AI Mock Interview**: Generate interview questions with model answers and feedback
- **AI Career Chatbot**: Conversational AI for career guidance queries
- **AI Personality Analysis**: Personality, learning, communication, leadership styles with best career matches
- **AI Future Career Trends**: Predict careers in demand, jobs in 2030, and future skills
- **AI Career Comparison**: Compare two careers on salary, growth, skills, demand, difficulty
- **AI Scholarship Recommendations**: Find scholarships based on profile
- **AI Daily Career Tip**: Personalized daily tip
- **AI Career Report**: Complete downloadable career report

### Core Features
- User authentication (Firebase Auth)
- User profile management
- Saved careers & bookmarks
- Chat history
- Learning progress tracking
- Responsive Material Design 3 UI

## Technology Stack

### Frontend
- Flutter Web
- Dart
- Material Design 3
- Provider (State Management)
- GoRouter (Navigation)

### Backend & Services
- Firebase Auth
- Cloud Firestore
- Firebase Storage
- Groq API (Primary AI Engine - llama-3.3-70b-versatile)
- Dio (Networking)

## Getting Started

### Prerequisites
- Flutter SDK (>=3.12.1)
- Dart SDK
- A Groq API Key (from [console.groq.com](https://console.groq.com))

### Installation

1. **Clone the repository**:
   ```bash
   cd career_navigator
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Environment Configuration**:
   Create a `.env` file in the project root directory and add your Groq API key:
   ```env
   GROQ_API_KEY=your_groq_api_key_here
   ```

4. **Firebase Setup (Optional for Demo)**:
   For Firebase integration, you'll need to set up a Firebase project and add the configuration to `lib/main.dart`.

### Run the App

#### Demo Mode (Without Firebase)
For testing purposes, you can use the demo credentials:
- **Demo Email**: demo@nextpath.ai
- **Demo Password**: demo1234

To run the app in Chrome:
```bash
flutter run -d chrome
```

To build for production:
```bash
flutter build web
```

## Project Structure

```
lib/
├── core/                  # Core utilities & constants
├── config/                # App configuration
│   ├── app_config.dart    # App settings
│   └── app_router.dart    # GoRouter configuration
├── services/              # Business logic services
│   ├── groq_service.dart  # Groq API integration
│   ├── firebase_service.dart  # Firebase integration
│   └── prompt_service.dart    # AI prompts
├── models/                # Data models
├── repositories/          # Data repositories
├── providers/             # State management
│   ├── auth_provider.dart
│   └── career_provider.dart
├── features/              # Feature modules
├── landing_page.dart      # Landing page
├── auth_page.dart         # Auth (login/signup) page
├── dashboard_page.dart    # Dashboard
├── assessment_page.dart   # Career assessment
├── colleges_page.dart     # College recommendations
├── path_page.dart         # Learning path
├── settings_page.dart     # Settings
└── main.dart              # App entry point
```

## Important Notes

- **Do NOT hardcode API keys or secrets**
- Keep `.env` file in `.gitignore`
- All AI responses are generated dynamically using Groq API
- No hardcoded career recommendations or logic
- Follow Clean Architecture principles

## Demo Credentials

For testing purposes before full Firebase integration, use these demo credentials:
- **Email**: demo@nextpath.ai
- **Password**: demo1234

## License

This project is created for educational/demo purposes.
