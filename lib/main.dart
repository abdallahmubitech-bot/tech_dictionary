import 'package:flutter/foundation.dart'
    show LicenseEntryWithLineBreaks, LicenseRegistry;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:netjargon/core/constants/app_spacing.dart';
import 'package:netjargon/core/constants/app_strings.dart';
import 'package:netjargon/core/router/app_router.dart';
import 'package:netjargon/core/theme/app_theme.dart';
import 'package:netjargon/core/theme/app_typography.dart';
import 'package:netjargon/core/theme/theme_x.dart';
import 'package:netjargon/core/widgets/empty_state_view.dart';
import 'package:netjargon/features/dictionary/data/bootstrap/dictionary_bootstrap.dart';
import 'package:netjargon/features/dictionary/data/datasources/local_json_data_source.dart';
import 'package:netjargon/features/dictionary/data/repositories/term_repository_impl.dart';
import 'package:netjargon/features/dictionary/domain/repositories/term_repository.dart';
import 'package:netjargon/features/dictionary/presentation/providers/dictionary_providers.dart';

/// Application entry point.
///
/// Font rendering is pinned to bundled assets before the first frame, and the
/// SIL Open Font License notices for those typefaces are registered with
/// [LicenseRegistry] so they appear in the standard licenses page.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  _registerBundledFontLicenses();

  runApp(const ProviderScope(child: NetJargonApp()));
}

/// Registers the license entries for the three bundled font families.
void _registerBundledFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    yield const LicenseEntryWithLineBreaks(
      <String>['PlusJakartaSans'],
      'Bundled under the SIL Open Font License 1.1. '
          'Copyright 2020 The Plus Jakarta Sans Project Authors '
          '(https://github.com/tokotype/PlusJakartaSans).',
    );
    yield const LicenseEntryWithLineBreaks(
      <String>['Inter'],
      'Bundled under the SIL Open Font License 1.1. '
          'Copyright 2020 The Inter Project Authors '
          '(https://github.com/rsms/inter).',
    );
    yield const LicenseEntryWithLineBreaks(
      <String>['JetBrainsMono'],
      'Bundled under the SIL Open Font License 1.1. '
          'Copyright 2020 The JetBrains Mono Project Authors '
          '(https://github.com/JetBrains/JetBrainsMono).',
    );
  });
}

/// Opens local storage and assembles the production [TermRepository].
///
/// Any storage error surfaces through the provider's error state so the UI
/// can show a retry screen instead of a crash.
Future<TermRepository> bootstrapRepository() async {
  const bootstrap = DictionaryBootstrap();
  final hiveSource = await bootstrap.initialize();
  return TermRepositoryImpl(
    bundledSource: LocalJsonDataSource(),
    hiveSource: hiveSource,
  );
}

/// Provider that performs the asynchronous repository bootstrap once.
final repositoryBootstrapProvider = FutureProvider<TermRepository>(
  (ref) => bootstrapRepository(),
  retry: (retryCount, error) => null,
);

/// Root widget: resolves storage, then hands the ready repository to the app.
class NetJargonApp extends ConsumerWidget {
  const NetJargonApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bootstrap = ref.watch(repositoryBootstrapProvider);

    return bootstrap.when(
      data: (repository) => ProviderScope(
        overrides: [termRepositoryProvider.overrideWithValue(repository)],
        child: const _RoutedApp(),
      ),
      loading: () => MaterialApp(
        title: AppStrings.App.name,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: const _StartupSplash(),
      ),
      error: (error, stackTrace) => MaterialApp(
        title: AppStrings.App.name,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        home: _StartupErrorView(
          onRetry: () => ref.invalidate(repositoryBootstrapProvider),
        ),
      ),
    );
  }
}

class _RoutedApp extends StatefulWidget {
  const _RoutedApp();

  @override
  State<_RoutedApp> createState() => _RoutedAppState();
}

class _RoutedAppState extends State<_RoutedApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = createAppRouter();
  }

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppStrings.App.name,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: _router,
    );
  }
}

class _StartupSplash extends StatelessWidget {
  const _StartupSplash();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                AppStrings.App.name,
                style: AppTypography.headline(color: palette.ink),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                AppStrings.App.tagline,
                textAlign: TextAlign.center,
                style: AppTypography.body(color: palette.muted),
              ),
              const SizedBox(height: AppSpacing.lg),
              SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: palette.accent,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StartupErrorView extends StatelessWidget {
  const _StartupErrorView({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: InlineErrorView(
                title: AppStrings.App.storageErrorTitle,
                message: AppStrings.App.startupFailure,
                retryLabel: AppStrings.App.retry,
                onRetry: onRetry,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
