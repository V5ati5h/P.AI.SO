# P.AI.SO — Personal AI Spending Organizer

An AI-powered personal finance management platform built with Flutter. Automatically tracks expenses from SMS, provides AI-driven insights, budget planning, investment monitoring, and bill reminders.

## Tech Stack

| Component | Choice |
|-----------|--------|
| Framework | Flutter 3.38+ |
| Language | Dart 3.10+ |
| State Management | GetX |
| Database | SQLite (sqflite) |
| Secure Storage | flutter_secure_storage |
| Charts | fl_chart, syncfusion_flutter_heatmap |
| AI | Groq API (qwen/qwen3-32b) |
| Notifications | flutter_local_notifications |
| Auth | local_auth + pin_code_fields |
| Analytics | — |
| Export | PDF (pdf), Excel (excel), share_plus |

## Features

### 1. Onboarding
- Welcome screens explaining SMS tracking, AI insights, budgets, income tracking, investments, bill reminders
- Setup wizard: name, currency, monthly income/salary date/budget, notification prefs
- SMS Read, Notification, Storage permissions
- Optional biometric/PIN lock

### 2. Dashboard
- Financial summary card (balance = income + credits - expenses - investments)
- Quick stats: Today/Week/Month/All Time (income, expense, savings, investments)
- Financial health score (0–100) based on spending, savings ratio, budget adherence, bill consistency
- Upcoming bills with due date/name/amount
- Recent 10 transactions with edit/delete/categorize

### 3. SMS Transaction Engine
- Auto-detect banks (SBI, HDFC, ICICI, Axis, Kotak, IDFC, PNB, BOB)
- UPI apps (Google Pay, PhonePe, Paytm, BHIM, Amazon Pay)
- Credit cards (Visa, Mastercard, RuPay, Amex)
- Extracts: amount, date, merchant, ref number, available balance, type (debit/credit/salary/refund/investment/EMI)
- AI categorization (Food, Grocery, Rent, Transport, Shopping, Entertainment, Healthcare, Utilities, Travel, Education, Investment, Salary, Miscellaneous)
- Duplicate prevention

### 4. Transaction Management
- Full CRUD: amount, category, date, notes, merchant, tags, payment method
- Archive support
- Bulk: multi-select, bulk categorize, bulk delete

### 5. Search & Filtering
- Date presets: Today, Yesterday, Last 7/30 Days, This/Last Month, Custom Range
- Filters: category, merchant, amount, tags, transaction type
- Search: merchant, notes, category, amount
- Sort: date/amount/category, asc/desc

### 6. Budget Planner
- Overall + per-category monthly budgets
- Track used, remaining, overspending
- Visual progress bars
- AI recommendations to reduce/save

### 7. Income Management
- Sources: Salary, Freelancing, Business, Rental, Investments, Other
- Monthly/annual income tracking
- Salary calendar + history + reminder

### 8. Investment Tracker
- Mutual Funds, Stocks, SIPs, FD, PPF, EPF, NPS, Crypto
- Total invested, monthly investment, portfolio allocation

### 9. Bills & Reminders
- Electricity, Water, Internet, Rent, EMI, Insurance, custom
- Repeat monthly/yearly, push notifications, dashboard integration

### 10. Analytics
- Expense breakdown (pie), monthly spending (bar), income vs expense (line), savings trend (area), category analysis (donut), spending heatmap (calendar)

### 11. AI Financial Assistant (Groq)
- Natural language queries: "How much did I spend on food last month?"
- AI insights: spending changes, savings rate
- Financial coach: budget improvements, saving opportunities
- Only accesses user-approved data

### 12. Reports
- Monthly/Quarterly/Annual reports
- Export PDF/Excel
- Share, download, email

### 13. Profile & Settings
- Profile: name, currency, salary date, budget
- Settings: theme, dark mode, biometric lock, notifications, backup, Groq API key, SMS sync, data import/export

## Architecture

```
lib/
├── core/                  # Shared across features
│   ├── constants/         # App constants, enums
│   ├── theme/             # Themes, typography, colors
│   ├── network/           # API client, interceptors
│   ├── services/          # Core services (sqflite, sms, notifications)
│   ├── utils/             # Helpers, formatters, validators
│   └── storage/           # Secure storage wrapper
├── features/              # Feature-first modular structure
│   ├── auth/              # Onboarding, biometrics, PIN
│   ├── dashboard/         # Home screen, summary, health score
│   ├── transactions/      # CRUD, bulk actions, archive
│   ├── sms_reader/        # SMS parsing engine, duplicate detection
│   ├── budgets/           # Budget creation, tracking, progress
│   ├── income/            # Salary, income sources, calendar
│   ├── investments/       # Investment types, portfolio
│   ├── reminders/         # Bills, recurring reminders, notifications
│   ├── analytics/         # Charts, reports, visualizations
│   ├── ai_assistant/      # Groq integration, chat, insights
│   ├── reports/           # PDF/Excel generation, export
│   └── profile/           # User settings, preferences
├── bindings/              # GetX dependency injection bindings
├── routes/                # GetX route definitions
└── main.dart              # App entry point
```

Each feature follows Clean Architecture:

```
feature/
├── data/          # Repositories, data sources, models
├── domain/        # Entities, use cases, repository interfaces
└── presentation/  # Controllers, widgets, pages
```

## Design

- **Style**: Premium, modern, minimal, glassmorphism, soft shadows, smooth animations
- **Material 3** with dynamic colors and responsive layouts
- **Typography**: Google Fonts — Inter (body), Sora (headings)
- **Animations**: Lottie for illustrations, smooth page transitions, animated charts

## Getting Started

### Prerequisites

- Flutter SDK 3.38+
- Dart 3.10+
- Android Studio / Xcode
- A Groq API key (for AI features)

### Setup

```bash
# Clone
git clone <repo-url>
cd pai_so

# Install dependencies
flutter pub get

# Run
flutter run
```

### Configuration

1. Set your Groq API key in Settings > Groq API Key
2. Grant SMS Read permission when prompted
3. Complete onboarding wizard

## Roadmap

**Phase 1** (current)
- Core expense tracking via SMS + manual
- Dashboard, budgets, income, investments
- AI assistant, analytics, reports
- Bill reminders, profile/settings

**Phase 2**
- Bank account aggregator integration
- UPI transaction import, OCR receipt scanning
- Voice & WhatsApp expense capture
- Family shared budgeting, AI goal planning
- Tax estimation, GST tracking, net worth dashboard

**Phase 3**
- Credit score monitoring, loan tracking
- Financial forecasting
- Investment API integrations
- AI portfolio recommendations
- Multi-device sync, web dashboard

## License

Private — All Rights Reserved.
