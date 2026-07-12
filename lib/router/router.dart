import 'package:go_router/go_router.dart';
import '../services/auth_service.dart';
import '../layouts/splash_screen.dart';
import '../layouts/main_layout.dart';
import '../pages/auth/login_page.dart';
import '../pages/auth/register_page.dart';
import '../pages/auth/forgot_password_page.dart';
import '../pages/dashboard/dashboard_page.dart';
import '../pages/finance/finance_list_page.dart';
import '../pages/finance/add_income_page.dart';
import '../pages/finance/add_expense_page.dart';
import '../pages/finance/finance_report_page.dart';
import '../pages/products/product_list_page.dart';
import '../pages/products/add_product_page.dart';
import '../pages/products/product_detail_page.dart';
import '../pages/products/edit_product_page.dart';
import '../pages/jobs/job_list_page.dart';
import '../pages/jobs/job_search_page.dart';
import '../pages/jobs/job_detail_page.dart';
import '../pages/notifications/notifications_page.dart';
import '../pages/profile/profile_page.dart';
import '../pages/profile/edit_profile_page.dart';
import '../pages/profile/settings_page.dart';
import '../pages/profile/activity_page.dart';
import '../pages/profile/about_page.dart';

final router = GoRouter(
  refreshListenable: AuthService.instance,
  initialLocation: '/splash',
  debugLogDiagnostics: false,
  redirect: (context, state) {
    final isLoggedIn = AuthService.instance.isLoggedIn;
    final location = state.matchedLocation;

    final isAuthPage = location == '/login' ||
        location == '/register' ||
        location == '/forgot-password' ||
        location == '/splash';

    if (!isLoggedIn && !isAuthPage) return '/login';
    if (isLoggedIn && isAuthPage) return '/dashboard';
    return null;
  },
  routes: [
    GoRoute(path: '/splash', builder: (_, _) => const SplashScreen()),
    GoRoute(path: '/login', builder: (_, _) => const LoginPage()),
    GoRoute(path: '/register', builder: (_, _) => const RegisterPage()),
    GoRoute(path: '/forgot-password', builder: (_, _) => const ForgotPasswordPage()),

    StatefulShellRoute.indexedStack(
      builder: (_, _, navigationShell) => MainLayout(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/dashboard',
              builder: (_, _) => const DashboardPage(),
              routes: [
                GoRoute(path: 'notifications', builder: (_, _) => const NotificationsPage()),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/finance',
              builder: (_, _) => const FinanceListPage(),
              routes: [
                GoRoute(path: 'add-income', builder: (_, _) => const AddIncomePage()),
                GoRoute(path: 'add-expense', builder: (_, _) => const AddExpensePage()),
                GoRoute(path: 'report', builder: (_, _) => const FinanceReportPage()),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/products',
              builder: (_, _) => const ProductListPage(),
              routes: [
                GoRoute(path: 'add', builder: (_, _) => const AddProductPage()),
                GoRoute(
                  path: ':id',
                  builder: (_, state) => ProductDetailPage(id: state.pathParameters['id']!),
                  routes: [
                    GoRoute(
                      path: 'edit',
                      builder: (_, state) => EditProductPage(id: state.pathParameters['id']!),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/jobs',
              builder: (_, _) => const JobListPage(),
              routes: [
                GoRoute(path: 'search', builder: (_, _) => const JobSearchPage()),
                GoRoute(
                  path: ':id',
                  builder: (_, state) => JobDetailPage(id: state.pathParameters['id']!),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (_, _) => const ProfilePage(),
              routes: [
                GoRoute(path: 'edit', builder: (_, _) => const EditProfilePage()),
                GoRoute(path: 'settings', builder: (_, _) => const SettingsPage()),
                GoRoute(path: 'activity', builder: (_, _) => const ActivityPage()),
                GoRoute(path: 'about', builder: (_, _) => const AboutPage()),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);
