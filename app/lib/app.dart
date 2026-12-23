import 'core/material.dart';
import 'core/theme.dart';
import 'l10n/farol_strings.dart';
import 'l10n/localization_delegates.dart';
import 'state/app_state.dart';
import 'ui/home_shell.dart';
import 'ui/widgets/farol_widgets.dart';

class FarolApp extends StatefulWidget {
  const FarolApp({super.key, required this.state});

  final FarolAppState state;

  @override
  State<FarolApp> createState() => _FarolAppState();
}

class _FarolAppState extends State<FarolApp> {
  @override
  void initState() {
    super.initState();
    widget.state.init();
  }

  @override
  void dispose() {
    widget.state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.state,
      builder: (context, _) {
        final state = widget.state;
        return MaterialApp(
          title: 'Farol',
          debugShowCheckedModeBanner: false,
          theme: buildFarolTheme(Brightness.light),
          darkTheme: buildFarolTheme(Brightness.dark),
          themeMode: state.preferences.themeMode,
          locale: Locale(state.languageCode),
          supportedLocales: FarolStrings.supportedLocales,
          localizationsDelegates: farolLocalizationsDelegates,
          home: state.isLoading
              ? const _SplashScreen()
              : HomeShell(state: state),
        );
      },
    );
  }
}

class _SplashScreen extends StatelessWidget {
  const _SplashScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BrandWordmark(size: 44),
            const SizedBox(height: 22),
            const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(height: 16),
            Text(
              context.l10n.t('boot_preparing'),
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
