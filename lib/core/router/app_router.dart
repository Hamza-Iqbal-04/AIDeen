import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';

// Screens
import '../../features/chat/presentation/screens/chat_list_screen.dart';
import '../../features/chat/presentation/screens/chat_screen.dart';
import '../../features/deen/presentation/screens/deen_dashboard_screen.dart';
import '../../features/scripture/presentation/screens/scripture_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/prompt_engine/presentation/screens/prompt_inspector_screen.dart';
import '../../features/prompt_engine/presentation/screens/context_manager_screen.dart';
import '../../features/voice/presentation/screens/voice_library_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/chats',
    navigatorKey: _rootNavigatorKey,
    routes: [
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return MainNavigationShell(child: child);
        },
        routes: [
          GoRoute(
            path: '/chats',
            builder: (context, state) => const ChatListScreen(),
            routes: [
              GoRoute(
                path: ':id',
                parentNavigatorKey: _rootNavigatorKey,
                builder: (context, state) {
                  final id = state.pathParameters['id']!;
                  final initialPrompt = state.uri.queryParameters['prompt'];
                  return ChatScreen(
                    chatId: id,
                    initialPrompt: initialPrompt,
                  );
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
            path: '/deen',
            builder: (context, state) => const DeenDashboardScreen(),
          ),
          GoRoute(
            path: '/scripture',
            builder: (context, state) => const ScriptureScreen(),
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
    final int currentIndex;
    if (location.startsWith('/deen')) {
      currentIndex = 1;
    } else if (location.startsWith('/scripture')) {
      currentIndex = 2;
    } else if (location.startsWith('/settings')) {
      currentIndex = 3;
    } else {
      currentIndex = 0;
    }
    final isDark = AppColors.isDark(context);
    final isApple = Theme.of(context).platform == TargetPlatform.iOS ||
        Theme.of(context).platform == TargetPlatform.macOS;

    return Scaffold(
      extendBody: true,
      body: child,
      bottomNavigationBar: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
          child: Container(
            decoration: BoxDecoration(
              color: (isDark ? const Color(0xFF000000) : const Color(0xFFF2F2F7))
                  .withValues(alpha: 0.92),
              border: Border(
                top: BorderSide(
                  color: AppColors.borderOf(context),
                  width: 0.5,
                ),
              ),
            ),
            child: SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildNavItem(
                        context: context,
                        index: 0,
                        currentIndex: currentIndex,
                        icon: isApple
                            ? CupertinoIcons.chat_bubble_fill
                            : Icons.chat_bubble_rounded,
                        inactiveIcon: isApple
                            ? CupertinoIcons.chat_bubble
                            : Icons.chat_bubble_outline_rounded,
                        label: 'Consultations',
                        route: '/chats',
                      ),
                      _buildNavItem(
                        context: context,
                        index: 1,
                        currentIndex: currentIndex,
                        icon: isApple
                            ? CupertinoIcons.compass_fill
                            : Icons.explore_rounded,
                        inactiveIcon: isApple
                            ? CupertinoIcons.compass
                            : Icons.explore_outlined,
                        label: 'Deen',
                        route: '/deen',
                      ),
                      _buildNavItem(
                        context: context,
                        index: 2,
                        currentIndex: currentIndex,
                        icon: isApple
                            ? CupertinoIcons.book_fill
                            : Icons.menu_book_rounded,
                        inactiveIcon: isApple
                            ? CupertinoIcons.book
                            : Icons.menu_book_outlined,
                        label: 'Scripture',
                        route: '/scripture',
                      ),
                      _buildNavItem(
                        context: context,
                        index: 3,
                        currentIndex: currentIndex,
                        icon: isApple
                            ? CupertinoIcons.gear_alt_fill
                            : Icons.settings_rounded,
                        inactiveIcon: isApple
                            ? CupertinoIcons.gear_alt
                            : Icons.settings_outlined,
                        label: 'Settings',
                        route: '/settings',
                      ),
                    ],
                  ),
                ),
              ),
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
    required IconData inactiveIcon,
    required String label,
    required String route,
  }) {
    final isSelected = index == currentIndex;
    final color =
        isSelected ? AppColors.primary : AppColors.textMutedOf(context);

    return Expanded(
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => context.go(route),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSelected ? icon : inactiveIcon,
              color: color,
              size: 24,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                letterSpacing: -0.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
