import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:brain_superstorm/features/home/views/home_screen.dart';
import 'package:brain_superstorm/features/archive/views/archive_screen.dart';
import 'package:brain_superstorm/features/archive/views/idea_detail_screen.dart';

final GlobalKey<NavigatorState> _rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<NavigatorState> _shellNavigatorKey = GlobalKey<NavigatorState>();

final GoRouter appRouter = GoRouter(
  navigatorKey: _rootNavigatorKey,
  initialLocation: '/',
  routes: [
    ShellRoute(
      navigatorKey: _shellNavigatorKey,
      builder: (BuildContext context, GoRouterState state, Widget child) {
        return ScaffoldWithBottomNav(child: child);
      },
      routes: [
        GoRoute(
          path: '/',
          pageBuilder: (BuildContext context, GoRouterState state) {
            return const NoTransitionPage<void>(child: HomeScreen());
          },
        ),
        GoRoute(
          path: '/archive',
          pageBuilder: (BuildContext context, GoRouterState state) {
            return const NoTransitionPage<void>(child: ArchiveScreen());
          },
        ),
      ],
    ),
    GoRoute(
      path: '/archive/:ideaId',
      parentNavigatorKey: _rootNavigatorKey,
      builder: (BuildContext context, GoRouterState state) {
        final String ideaId = state.pathParameters['ideaId']!;
        return IdeaDetailScreen(ideaId: ideaId);
      },
    ),
  ],
);

class ScaffoldWithBottomNav extends StatelessWidget {
  final Widget child;

  const ScaffoldWithBottomNav({super.key, required this.child});

  int _currentIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/archive')) return 1;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: child,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex(context),
        onTap: (int index) {
          switch (index) {
            case 0:
              context.go('/');
              break;
            case 1:
              context.go('/archive');
              break;
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: '홈',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.archive_outlined),
            activeIcon: Icon(Icons.archive),
            label: '보관함',
          ),
        ],
      ),
    );
  }
}
