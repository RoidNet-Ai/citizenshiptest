import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/l10n/strings.dart';
import 'core/store/app_store.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/banner_ad_widget.dart';
import 'features/challenge/challenge_page.dart';
import 'features/exam/exam_page.dart';
import 'features/flashcards/flashcards_page.dart';
import 'features/home/home_page.dart';
import 'features/interview/spoken_interview_page.dart';
import 'features/listen/listen_page.dart';
import 'features/mistakes/mistakes_page.dart';
import 'features/n400/n400_page.dart';
import 'features/officials/officials_page.dart';
import 'features/onboarding/onboarding_page.dart';
import 'features/plan/plan_page.dart';
import 'features/practice/practice_page.dart';
import 'features/reading/reading_page.dart';
import 'features/writing/writing_page.dart';
import 'features/settings/settings_page.dart';
import 'features/splash/splash_page.dart';
import 'features/guide/guide_page.dart';
import 'features/stats/stats_page.dart';
import 'features/study/study_page.dart';

final _router = GoRouter(
  initialLocation: '/splash',
  routes: [
    GoRoute(path: '/splash', builder: (_, _) => const SplashPage()),
    GoRoute(path: '/onboarding', builder: (_, _) => const OnboardingPage()),
    GoRoute(path: '/practice', builder: (_, _) => const PracticePage()),
    GoRoute(path: '/challenge', builder: (_, _) => const ChallengePage()),
    GoRoute(path: '/flashcards', builder: (_, _) => const FlashcardsPage()),
    GoRoute(path: '/mistakes', builder: (_, _) => const MistakesPage()),
    GoRoute(path: '/officials', builder: (_, _) => const OfficialsPage()),
    GoRoute(path: '/guide', builder: (_, _) => const GuidePage()),
    GoRoute(path: '/reading', builder: (_, _) => const ReadingPage()),
    GoRoute(path: '/writing', builder: (_, _) => const WritingPage()),
    GoRoute(path: '/n400', builder: (_, _) => const N400Page()),
    GoRoute(path: '/listen', builder: (_, _) => const ListenPage()),
    GoRoute(
      path: '/interview',
      builder: (_, _) => const SpokenInterviewPage(),
    ),
    GoRoute(path: '/plan', builder: (_, _) => const PlanPage()),
    StatefulShellRoute.indexedStack(
      builder: (context, state, shell) => _Shell(shell: shell),
      branches: [
        StatefulShellBranch(
          routes: [GoRoute(path: '/home', builder: (_, _) => const HomePage())],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/study', builder: (_, _) => const StudyPage()),
          ],
        ),
        StatefulShellBranch(
          routes: [GoRoute(path: '/exam', builder: (_, _) => const ExamPage())],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/stats', builder: (_, _) => const StatsPage()),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
          ],
        ),
      ],
    ),
  ],
);

class CitizenshipApp extends ConsumerWidget {
  const CitizenshipApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final app = ref.watch(appProvider);
    final mode = switch (app.themeCode) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    // Keep the string tables in sync with the stored choice; the widget
    // tree rebuilds on change because CitizenshipApp watches appProvider.
    S.setLocale(app.languageCode);
    return MaterialApp.router(
      routerConfig: _router,
      title: S.appName,
      debugShowCheckedModeBanner: false,
      // Filipino material widgets: flutter_localizations ships 'fil'.
      locale: Locale(app.languageCode == 'tl' ? 'fil' : app.languageCode),
      supportedLocales: const [
        Locale('en'),
        Locale('ar'),
        Locale('es'),
        Locale('zh'),
        Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
        Locale('vi'),
        Locale('fil'),
        Locale('hi'),
        Locale('ko'),
      ],
      // GlobalMaterialLocalizations.delegates adds the Cupertino and
      // widgets delegates too, so every supported locale (ar, hi, ...) has
      // full coverage.
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: AppTheme.build(Brightness.light, languageCode: app.languageCode),
      darkTheme: AppTheme.build(Brightness.dark, languageCode: app.languageCode),
      themeMode: mode,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(app.textScale)),
        child: child!,
      ),
    );
  }
}

class _Shell extends StatefulWidget {
  const _Shell({required this.shell});
  final StatefulNavigationShell shell;

  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  DateTime? _lastBack;

  @override
  Widget build(BuildContext context) {
    final shell = widget.shell;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (shell.currentIndex != 0) {
          shell.goBranch(0);
          return;
        }
        final now = DateTime.now();
        if (_lastBack == null ||
            now.difference(_lastBack!) > const Duration(seconds: 2)) {
          _lastBack = now;
          ScaffoldMessenger.of(context)
            ..clearSnackBars()
            ..showSnackBar(
              SnackBar(
                // Floating above the banner + bottom bar so the notice is
                // always visible; both languages, per owner rule.
                behavior: SnackBarBehavior.floating,
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 190),
                content: const Text(
                  'Press back again to exit\nاضغط مرة ثانية للخروج',
                  textAlign: TextAlign.center,
                ),
                duration: const Duration(seconds: 2),
              ),
            );
        } else {
          SystemNavigator.pop();
        }
      },
      child: Scaffold(
        body: shell,
        // Banner fully visible ABOVE a slim bottom bar; it collapses to
        // nothing while loading / on no-fill / for Pro (no blank frame).
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BannerAdWidget(),
            MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: NavigationBar(
              height: 60,
              labelBehavior:
                  NavigationDestinationLabelBehavior.alwaysShow,
          selectedIndex: shell.currentIndex,
          onDestinationSelected: (i) =>
              shell.goBranch(i, initialLocation: i == shell.currentIndex),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home),
              label: S.navHome,
            ),
            NavigationDestination(
              icon: const Icon(Icons.menu_book_outlined),
              selectedIcon: const Icon(Icons.menu_book),
              label: S.navStudy,
            ),
            NavigationDestination(
              icon: const Icon(Icons.fact_check_outlined),
              selectedIcon: const Icon(Icons.fact_check),
              label: S.navExam,
            ),
            NavigationDestination(
              icon: const Icon(Icons.insights_outlined),
              selectedIcon: const Icon(Icons.insights),
              label: S.navStats,
            ),
              NavigationDestination(
                icon: const Icon(Icons.settings_outlined),
                selectedIcon: const Icon(Icons.settings),
                label: S.navSettings,
              ),
            ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
