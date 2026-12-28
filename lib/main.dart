import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/theme.dart';
import 'providers/app_providers.dart';
import 'screens/main_shell.dart';
import 'screens/onboarding/onboarding_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID');
  runApp(const ProviderScope(child: MoneyLogApp()));
}

class MoneyLogApp extends ConsumerWidget {
  const MoneyLogApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);

    return MaterialApp(
      title: 'MoneyLog',
      scrollBehavior: const _NoScrollbarBehavior(),
      debugShowCheckedModeBanner: false,
      theme: buildMoneyLogTheme(),
      home: profileAsync.when(
        loading: () => const _SplashScreen(),
        error: (err, _) => Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Gagal memuat penyimpanan lokal:\n$err',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
        data: (profile) => profile.onboardingDone
            ? const MainShell()
            : const OnboardingScreen(),
      ),
    );
  }
}

/// Sembunyikan scrollbar di seluruh aplikasi agar tampilan bersih.
class _NoScrollbarBehavior extends MaterialScrollBehavior {
  const _NoScrollbarBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) =>
      child;
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MoneyLogColors.primary,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: MoneyLogColors.alpha(Colors.white, 0.14),
                borderRadius: BorderRadius.circular(22),
              ),
              child: const Icon(
                Icons.account_balance_wallet_rounded,
                color: Colors.white,
                size: 38,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'MoneyLog',
              style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
