import 'package:get/get.dart';
import '../features/auth/presentation/pages/onboarding_page.dart';
import '../features/auth/presentation/pages/setup_wizard_page.dart';
import '../features/auth/presentation/pages/pin_lock_page.dart';
import '../features/dashboard/presentation/pages/home_page.dart';
import '../features/transactions/presentation/pages/add_transaction_page.dart';
import '../features/budgets/presentation/pages/budget_page.dart';
import '../features/budgets/presentation/pages/add_budget_page.dart';
import '../features/income/presentation/pages/income_page.dart';
import '../features/income/presentation/pages/add_income_page.dart';
import '../features/investments/presentation/pages/investment_page.dart';
import '../features/investments/presentation/pages/add_investment_page.dart';
import '../features/reminders/presentation/pages/reminder_page.dart';
import '../features/reminders/presentation/pages/add_reminder_page.dart';
import '../features/reports/presentation/pages/report_page.dart';
import '../features/profile/presentation/pages/edit_profile_page.dart';
import '../features/sms_reader/presentation/pages/sms_settings_page.dart';

class AppPages {
  static const initial = '/onboarding';

  static final routes = <GetPage>[
    GetPage(name: '/onboarding', page: () => const OnboardingPage()),
    GetPage(name: '/setup-wizard', page: () => const SetupWizardPage()),
    GetPage(name: '/pin-lock', page: () => const PinLockPage()),
    GetPage(name: '/home', page: () => const HomePage()),
    GetPage(name: '/add-transaction', page: () => const AddTransactionPage()),
    GetPage(name: '/budgets', page: () => const BudgetPage()),
    GetPage(name: '/add-budget', page: () => const AddBudgetPage()),
    GetPage(name: '/income', page: () => const IncomePage()),
    GetPage(name: '/add-income', page: () => const AddIncomePage()),
    GetPage(name: '/investments', page: () => const InvestmentPage()),
    GetPage(name: '/add-investment', page: () => const AddInvestmentPage()),
    GetPage(name: '/reminders', page: () => const ReminderPage()),
    GetPage(name: '/add-reminder', page: () => const AddReminderPage()),
    GetPage(name: '/reports', page: () => const ReportPage()),
    GetPage(name: '/edit-profile', page: () => const EditProfilePage()),
    GetPage(name: '/sms-settings', page: () => const SmsSettingsPage()),
  ];
}
