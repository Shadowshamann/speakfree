import 'package:go_router/go_router.dart';
import '../views/home_screen.dart';
import '../views/pin_screen.dart';
import '../views/add_card_screen.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const HomeScreen(),
    ),
    GoRoute(
      path: '/pin',
      builder: (context, state) => const PinScreen(),
    ),
    GoRoute(
      path: '/caregiver',
      builder: (context, state) => const AddCardScreen(),
    ),
  ],
);