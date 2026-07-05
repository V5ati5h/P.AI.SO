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
| Charts | fl_chart |
| AI | Groq API (llama-3.3-70b-versatile, switchable) |
| Notifications | flutter_local_notifications |
| Auth | local_auth + pin_code_fields |
| SMS | android_sms_reader + custom BroadcastReceiver |
| Markdown | flutter_markdown |
| Export | PDF (pdf), Excel (excel), share_plus |
| Fonts | google_fonts (Inter, Sora) |

## Features

### 1. Onboarding
- Welcome screens explaining SMS tracking, AI insights, budgets, income tracking, investments, bill reminders
- Setup wizard: name, currency, monthly income/salary date/budget, permission prefs
- SMS Read, Notification permissions
- Optional biometric/PIN lock setup

### 2. Dashboard
- Financial summary card (balance, income, expenses, savings, investments)
- Financial health score (0–100) — weighted from savings rate, budget adherence, spending consistency, bill payment ratio
- Upcoming bills with due date/name/amount
- Recent transactions

### 3. SMS Transaction Engine
- **Real-time auto-import** — `BroadcastReceiver` listens for `SMS_RECEIVED` even when app is closed; pending SMS processed on next open
- **Live listener** — `AndroidSMSReader.observeIncomingMessages()` stream processes SMS instantly when app is alive
- **Manual scan** — reads last 100 inbox messages on demand
- **Bank detection** — SBI, HDFC, ICICI, Axis, Kotak, IDFC, PNB, BOB, Google Pay, PhonePe, Paytm, BHIM, Amazon Pay
- **Parsing** — extracts amount, merchant, reference number, type (debit/credit/salary/refund/EMI)
- **Duplicate prevention** — skips transactions by reference number
- **Auto-sync toggle** — persisted in user settings, starts/stops the native receiver

### 4. Transaction Management
- Full CRUD: amount, category, date, notes, merchant, tags, payment method
- **Custom categories** — add new categories inline from the transaction form (persisted)
- **Custom transaction types** — add types like "loan" inline from the transaction form (persisted)
- Archive support
- Bulk: multi-select, bulk categorize, bulk delete

### 5. Search & Filtering
- Date presets: Today, Yesterday, Last 7/30 Days, This Month, Custom Range
- Filters: category (including custom), type, amount range
- Search: merchant, notes, category, reference number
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
- Expense breakdown (pie chart)
- Monthly spending (bar chart)
- Income vs expense with ratio indicator
- Month picker navigation

### 11. AI Financial Assistant (Groq)
- **Function calling** — AI can query transactions, budgets, income, investments, reminders, and create transactions on your behalf
- **8 tools**: get_financial_summary, get_transactions, get_analytics, create_transaction, get_budgets, get_income, get_investments, get_reminders
- **Model selector** — switch between 6 models (llama, qwen, openai/gpt-oss, llama-4-scout) from the chat input bar
- **Markdown rendering** — responses render headings, tables, code blocks, lists
- **Chat history** — messages persisted in SQLite, survives app restarts
- Clear history option
- Natural language queries about budgets, income, investments, spending
- Suggestion chips for quick queries
- Financial context injected with every query (current month income/expenses/budget)

### 12. Reports
- Monthly/Quarterly/Annual reports
- Export PDF/Excel
- Share, download

### 13. Profile & Settings
- Profile: name, currency, salary date, budget
- Settings: theme (light/dark), biometric lock, notifications, SMS sync toggle, Groq API key
- SMS Settings page: permission status, auto-sync toggle with live status indicator, processed SMS count, manual scan button
- SMS sync toggle syncs with real-time SMS listener
- Logout

## Architecture

```
lib/
├── core/                  # Shared across features
│   ├── constants/         # Categories, types, payment methods
│   ├── theme/             # Material 3 light/dark themes
│   ├── services/          # Database, SMS, Groq, notifications
│   ├── models/            # Shared data models
│   └── utils/             # Formatters, helpers
├── features/              # Feature-first modular structure
│   ├── auth/              # Onboarding, biometrics, PIN, setup wizard
│   ├── dashboard/         # Home screen, summary, health score
│   ├── transactions/      # CRUD, bulk actions, archive, custom categories/types
│   ├── sms_reader/        # SMS parsing, auto-import, pending queue
│   ├── budgets/           # Budget creation, tracking, progress
│   ├── income/            # Salary, income sources, calendar
│   ├── investments/       # Investment types, portfolio
│   ├── reminders/         # Bills, recurring reminders, notifications
│   ├── analytics/         # Charts, visualizations
│   ├── ai_assistant/      # Groq integration, markdown chat, history
│   ├── reports/           # PDF/Excel generation, export
│   └── profile/           # User settings, preferences, SMS sync
├── bindings/              # GetX dependency injection
├── routes/                # GetX route definitions
└── main.dart              # App entry point
```

```
android/
└── app/src/main/kotlin/com/paiso/pai_so/
    ├── MainActivity.kt    # MethodChannel for SMS bridge
    └── SmsReceiver.kt     # BroadcastReceiver for SMS_RECEIVED
```

## Design

- **Material 3** with dynamic color scheme
- **Typography**: Inter (body) + Sora (headings) via Google Fonts
- Cards-based UI with consistent padding and rounded corners
- Dark mode support via `UserSettingsModel.themeMode`

## Getting Started

### Prerequisites

- Flutter SDK 3.38+
- Dart 3.10+
- Android device/emulator (SMS features Android-only)
- A Groq API key (for AI features)

### Setup

```bash
git clone <repo-url>
cd pai_so
flutter pub get
flutter run
```

### Configuration

### Setup
1. Set your Groq API key in Profile > Groq API Key (then switch model in AI Assistant if desired)
2. Grant SMS Read permission when prompted
3. Complete onboarding + setup wizard (supports PIN + biometric simultaneously)
4. Enable Auto-Sync in Profile > SMS Settings for real-time transaction import

## SMS Auto-Import Architecture

```
SMS arrives
    │
    ▼
SmsReceiver.kt (BroadcastReceiver)
    │
    ├─ App in foreground ──► AndroidSMSReader.observeIncomingMessages()
    │                              │
    │                              ▼
    │                         SmsController.processSms()
    │                              │
    │                              ▼
    │                         Transaction saved to SQLite
    │
    └─ App closed ──► SharedPreferences (pending queue)
                           │
                    App opens ──► MethodChannel.getPendingSms()
                                      │
                                      ▼
                                 SmsController._processPendingSms()
                                      │
                                      ▼
                                 Transaction saved to SQLite
```

## Roadmap

**Phase 1** (current)
- Core expense tracking via SMS + manual
- Real-time SMS auto-import with background receiver
- Custom categories and transaction types
- Dashboard, budgets, income, investments
- AI assistant with markdown + chat history
- Analytics, reports, bill reminders
- Profile/settings with sync toggles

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
