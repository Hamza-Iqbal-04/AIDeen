import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';

// Screens
import '../../features/deen/presentation/screens/deen_dashboard_screen.dart';
import '../../features/scripture/presentation/screens/scripture_screen.dart';
import '../../features/chat/presentation/screens/chat_list_screen.dart';
import '../../features/chat/presentation/screens/chat_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/prompt_engine/presentation/screens/prompt_inspector_screen.dart';
import '../../features/prompt_engine/presentation/screens/context_manager_screen.dart';
import '../../features/voice/presentation/screens/voice_library_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/deen',
    navigatorKey: _rootNavigatorKey,
    routes: [
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return MainNavigationShell(child: child);
        },
        routes: [
          GoRoute(
            path: '/deen',
            builder: (context, state) => const DeenDashboardScreen(),
          ),
          GoRoute(
            path: '/quran',
            builder: (context, state) => const ScriptureScreen(),
          ),
          GoRoute(
            path: '/chats',
            builder: (context, state) => const ChatListScreen(),
            routes: [
              GoRoute(
                path: ':id',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) {
                  final id = state.pathParameters['id']!;
                  return ChatScreen(chatId: id);
                },
                routes: [
                  GoRoute(
                    path: 'inspector',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      return PromptInspectorScreen(chatId: id);
                    },
                  ),
                  GoRoute(
                    path: 'context',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) {
                      final id = state.pathParameters['id']!;
                      return ContextManagerScreen(chatId: id);
                    },
                  ),
                ],
              ),
            ],
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/voice/library',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (context, state) => const VoiceLibraryScreen(),
      ),
    ],
  );
});

class MainNavigationShell extends StatelessWidget {
  final Widget child;

  const MainNavigationShell({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    int currentIndex = 0;
    if (location.startsWith('/quran')) {
      currentIndex = 1;
    } else if (location.startsWith('/chats')) {
      currentIndex = 2;
    } else if (location.startsWith('/settings')) {
      currentIndex = 3;
    }

    final isApple = Theme.of(context).platform == TargetPlatform.iOS ||
        Theme.of(context).platform == TargetPlatform.macOS;

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.surfaceOf(context),
          border: Border(
            top: BorderSide(
              color: AppColors.borderOf(context),
              width: 0.5,
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 54,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildNavItem(
                  context: context,
                  index: 0,
                  currentIndex: currentIndex,
                  icon: isApple ? CupertinoIcons.compass : Icons.explore_outlined,
                  activeIcon: isApple ? CupertinoIcons.compass_fill : Icons.explore_rounded,
                  label: 'Deen',
                  route: '/deen',
                ),
                _buildNavItem(
                  context: context,
                  index: 1,
                  currentIndex: currentIndex,
                  icon: isApple ? CupertinoIcons.book : Icons.menu_book_outlined,
                  activeIcon: isApple ? CupertinoIcons.book_fill : Icons.menu_book_rounded,
                  label: 'Scripture',
                  route: '/quran',
                ),
                _buildNavItem(
                  context: context,
                  index: 2,
                  currentIndex: currentIndex,
                  icon: isApple ? CupertinoIcons.chat_bubble_2 : Icons.chat_bubble_outline_rounded,
                  activeIcon: isApple ? CupertinoIcons.chat_bubble_2_fill : Icons.chat_bubble_rounded,
                  label: 'Assistant',
                  route: '/chats',
                ),
                _buildNavItem(
                  context: context,
                  index: 3,
                  currentIndex: currentIndex,
                  icon: isApple ? CupertinoIcons.gear_alt : Icons.settings_outlined,
                  activeIcon: isApple ? CupertinoIcons.gear_alt_fill : Icons.settings_rounded,
                  label: 'Settings',
                  route: '/settings',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required BuildContext context,
    required int index,
    required int currentIndex,
    required IconData icon,
    required IconData activeIcon,
    required String label,
    required String route,
  }) {
    final isSelected = index == currentIndex;
    final color = isSelected ? AppColors.emerald : AppColors.textMutedOf(context);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => context.go(route),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? activeIcon : icon,
              color: color,
              size: 23,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10.5,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                letterSpacing: -0.1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
