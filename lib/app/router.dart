import 'package:go_router/go_router.dart';
import '../features/shell/shell_screen.dart';
import '../features/home/home_screen.dart';
import '../features/search/search_screen.dart';
import '../features/favorites/favorites_screen.dart';
import '../features/notifications/notifications_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/jobs/job_detail_screen.dart';
import '../features/authentication/login_screen.dart';
import '../features/authentication/register_screen.dart';
import '../features/authentication/forgot_password_screen.dart';
import '../features/splash/splash_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
final appRouter = GoRouter(initialLocation: '/splash', routes: [
  GoRoute(path: '/splash', builder: (_,__)=> const SplashScreen()),
  GoRoute(path: '/onboarding', builder: (_,__)=> const OnboardingScreen()),
  GoRoute(path: '/login', builder: (_,__)=> const LoginScreen()),
  GoRoute(path: '/register', builder: (_,__)=> const RegisterScreen()),
  GoRoute(path: '/forgot', builder: (_,__)=> const ForgotPasswordScreen()),
  ShellRoute(builder: (_,__,child)=> ShellScreen(child: child), routes: [
    GoRoute(path: '/', builder: (_,__)=> const HomeScreen()),
    GoRoute(path: '/search', builder: (_,__)=> const SearchScreen()),
    GoRoute(path: '/favorites', builder: (_,__)=> const FavoritesScreen()),
    GoRoute(path: '/alerts', builder: (_,__)=> const NotificationsScreen()),
    GoRoute(path: '/profile', builder: (_,__)=> const ProfileScreen()),
    GoRoute(path: '/job/:id', builder: (_,s)=> JobDetailScreen(jobId: s.pathParameters['id'] ?? '1')),
  ]),
]);
