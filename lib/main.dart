import 'package:film_wise_mobile/account/blocs/login_bloc.dart';
import 'package:film_wise_mobile/account/captcha/captcha.dart';
import 'package:film_wise_mobile/account/data/google_auth.dart';
import 'package:film_wise_mobile/account/data/login_repo.dart';
import 'package:film_wise_mobile/core/show_spoilers.dart';
import 'package:film_wise_mobile/core/show_talking.dart';
import 'package:film_wise_mobile/core/app_locale.dart';
import 'package:film_wise_mobile/core/auth/auth_cubit.dart';
import 'package:film_wise_mobile/core/auth/auth_gate.dart';
import 'package:film_wise_mobile/core/auth/auth_state.dart';
import 'package:film_wise_mobile/core/auth/auth_token_store.dart';
import 'package:film_wise_mobile/core/l10n_context.dart';
import 'package:film_wise_mobile/core/motion.dart';
import 'package:film_wise_mobile/core/widgets/page_change.dart';
import 'package:film_wise_mobile/core/routing/app_address.dart';
import 'package:film_wise_mobile/core/routing/app_router.dart';
import 'package:film_wise_mobile/core/routing/linked_pages.dart';
import 'package:film_wise_mobile/core/realtime/realtime.dart';
import 'package:film_wise_mobile/core/session.dart';
import 'package:film_wise_mobile/core/page_scale/page_scale.dart';
import 'package:film_wise_mobile/core/theme/app_theme.dart';
import 'package:film_wise_mobile/core/widgets/ios_glass.dart';
import 'package:film_wise_mobile/core/theme/text_size.dart';
import 'package:film_wise_mobile/core/web_phone_frame.dart';
import 'package:film_wise_mobile/core/widgets/app_sheet.dart';
import 'package:film_wise_mobile/core/widgets/paper_grain.dart';
import 'package:film_wise_mobile/core/widgets/app_toast.dart';
import 'package:film_wise_mobile/features/angel_bird/angel_bird_host.dart';
import 'package:film_wise_mobile/features/home/bloc/home_bloc.dart';
import 'package:film_wise_mobile/features/home/bloc/home_screen_event.dart';
import 'package:film_wise_mobile/features/home/data/home_repository.dart';
import 'package:film_wise_mobile/features/home/views/home_screen.dart';
import 'package:film_wise_mobile/features/onboarding/views/onboarding_screen.dart';
import 'package:film_wise_mobile/features/profile/data/profile_repository.dart';
import 'package:film_wise_mobile/features/social/data/social_repository.dart';
import 'package:film_wise_mobile/features/social/views/notices/notice_host.dart';
import 'package:film_wise_mobile/features/messaging/data/messaging_repository.dart';
import 'package:film_wise_mobile/features/stories/data/story_repository.dart';
import 'package:film_wise_mobile/features/streak/data/evening_reminder.dart';
import 'package:film_wise_mobile/features/streak/views/streak_host.dart';
import 'package:film_wise_mobile/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'account/views/pages/login.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:film_wise_mobile/features/tour/views/tour_layer.dart';

void main() async {
  // Addresses like /film/tt0110912, without a #. Does nothing off the web.
  usePathUrlStrategy();
  // Read now: the router changes the address once the app is up.
  TourLayer.arrivedByInvite = TourLayer.isInvite(Uri.base);
  // Sets up Flutter, drawing the page alike on every computer screen.
  PageScaleBinding();

  LastClick.listen();

  await AppLocale.load();
  await AppThemeMode.load();
  await ShowSpoilers.load();
  await ShowTalking.load();
  await EveningReminder.load();

  // Restore the session before the first frame so the app opens already
  // knowing whether the person is a guest or signed in.
  final auth = AuthCubit(store: SharedPrefsAuthTokenStore());
  await auth.restore();
  // One realtime socket while signed in, only when the build enables it;
  // screens poll REST whenever it is off or down.
  if (RealtimeService.enabled) RealtimeAuthLink(auth, RealtimeService.instance);

  runApp(PageScaleQuery(child: MyApp(auth: auth)));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, required this.auth});

  final AuthCubit auth;

  static final navigatorKey = GlobalKey<NavigatorState>();

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  static final navigatorKey = MyApp.navigatorKey;

  /// Pages and the browser's address bar and history, kept in step.
  late final AppRouter _router = AppRouter(
    navigatorKey: navigatorKey,
    isSignedIn: () => Session.isLoggedIn,
    onGenerateRoute: _namedRoute,
    pageFor: pageForAddress,
    // On the web people arrive from links and search engines; let them read.
    guestsRead: kIsWeb,
  );
  late final RouterConfig<Object> _routerConfig = RouterConfig<PageTrail>(
    routerDelegate: _router,
    routeInformationParser: const PageTrailParser(),
    routeInformationProvider: PageTrailProvider(router: _router),
    backButtonDispatcher: RootBackButtonDispatcher(),
  );

  Route<dynamic>? _namedRoute(RouteSettings settings) {
    final WidgetBuilder? builder = switch (settings.name) {
      // Home is the front door for guests and members alike.
      AppAddress.home || '/home' => _homeRoute,
      // Decided when the route opens, not when it rebuilds: signing in must
      // not turn the closing login page into a second Home.
      loginRouteName =>
        authInitialRoute(widget.auth.state) == '/' ? _homeRoute : _loginRoute,
      onboardingRouteName => (_) => const OnboardingScreen(),
      _ => null,
    };
    return builder == null
        ? null
        : MaterialPageRoute<dynamic>(builder: builder, settings: settings);
  }

  Widget _loginRoute(BuildContext context) {
    return RepositoryProvider<LoginRepo>(
      create: (context) => LoginRepo(),
      child: BlocProvider<LoginBLoc>(
        create: (context) => LoginBLoc(
          context.read<LoginRepo>(),
          google: const GoogleSignInAuth(),
          captcha: Captcha.fromEnvironment(),
        ),
        child: const Login(),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    AppThemeMode.current.addListener(_applyPalette);
    AppPalette.current = _resolvePalette();
  }

  @override
  void dispose() {
    AppThemeMode.current.removeListener(_applyPalette);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() => _applyPalette();

  AppPalette _resolvePalette() => AppThemeMode.paletteFor(
        AppThemeMode.current.value,
        WidgetsBinding.instance.platformDispatcher.platformBrightness,
      );

  /// Swaps the palette and rebuilds every widget, keeping their state, since
  /// most of them read [AppColors] directly rather than through the theme.
  void _applyPalette() {
    final next = _resolvePalette();
    if (identical(next, AppPalette.current) || !mounted) return;
    AppPalette.current = next;
    setState(() {});
    void rebuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(rebuild);
    }

    (context as Element).visitChildren(rebuild);
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.current;
    return BlocProvider<AuthCubit>.value(
      value: widget.auth,
      child: ValueListenableBuilder<Locale?>(
        valueListenable: AppLocale.current,
        builder: (context, locale, child) => MaterialApp.router(
          routerConfig: _routerConfig,
          locale: locale,
          onGenerateTitle: (context) => context.l10n.appWindowTitle,
          debugShowCheckedModeBanner: false,
          // Phone browsers paint their own bars in it.
          color: palette.background,
          // Pages of the web app change in their own way; see
          // core/widgets/page_change.dart.
          theme: kIsWeb
              ? AppTheme.forPalette(palette).copyWith(
                  pageTransitionsTheme: PageTransitionsTheme(builders: {
                    for (final platform in TargetPlatform.values)
                      platform: const WebPageTransitionsBuilder(),
                  }),
                )
              : AppTheme.forPalette(palette),
          themeAnimationDuration: Duration.zero,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => MediaQuery(
            // Inside the web iPhone frame it gets the phone's safe area.
            data: withWebPhoneFrameInsets(MediaQuery.of(context), isWeb: kIsWeb)
                .copyWith(
              disableAnimations: stillPictures(context),
              textScaler: isGlassPhone(context)
                  ? IosTextScaler(MediaQuery.textScalerOf(context))
                  : WideTextScaler.forWidth(MediaQuery.sizeOf(context).width,
                      MediaQuery.textScalerOf(context)),
            ),
            // Default status-bar style for the theme. Screens that draw under
            // the status bar (the profile cover) set their own; this one
            // applies everywhere else, so their style never sticks.
            child: AnnotatedRegion<SystemUiOverlayStyle>(
              value: palette.isDark
                  ? SystemUiOverlayStyle.light
                  : SystemUiOverlayStyle.dark,
              child: PaperGrain(
                color: palette.grain,
                child: AngelBirdHost(
                  navigatorKey: navigatorKey,
                  child: StreakHost(
                    navigatorKey: navigatorKey,
                    child: NoticeHost(
                      navigatorKey: navigatorKey,
                      child: ToastWidth(child: child!),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _homeRoute(BuildContext context) => BlocProvider<HomeBloc>(
      create: (context) => HomeBloc(
        repository: ApiHomeRepository(),
        gateway: FakePointsGateway(),
        isSignedIn: () => Session.isLoggedIn,
      )..add(const HomeStarted()),
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, auth) => HomeScreen(
          profile: ProfileRepository(),
          social: SocialRepository(),
          stories: ApiStoryRepository(),
          messaging: ApiMessagingRepository(),
          signedIn: auth is AuthAuthenticated,
          showTour: kIsWeb,
        ),
      ),
    );
