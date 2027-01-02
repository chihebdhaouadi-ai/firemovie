import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/auth/auth_cubit.dart';
import '../../../core/auth/auth_gate.dart';
import '../../../core/ios_motion.dart';
import '../../../core/l10n_context.dart';
import '../../../core/motion.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/bee_face.dart';
import '../../../core/widgets/ios_glass.dart';
import '../../../features/home/views/widgets/calm/calm_controls.dart';
import '../../../l10n/app_localizations.dart';
import '../../blocs/login_bloc.dart';
import '../../blocs/login_event.dart';
import '../../blocs/login_state.dart';
import '../../captcha/captcha.dart';
import '../../captcha/captcha_view.dart';
import '../../data/auth_entity.dart';
import '../widgets/auth_parts.dart';
import '../widgets/auth_shell.dart';
import '../widgets/google_auth_button.dart';
import '../widgets/ios_auth_shell.dart';
import '../widgets/ios_welcome.dart';
import 'forgot_password.dart';

/// Signing up asks one thing at a time: the account, then the public name.
/// On iPhone people without an account are welcomed first.
enum _AuthStep { welcome, signIn, account, username }

/// Sign-in and sign-up. The bee watches while the email is typed and looks
/// away from the password.
class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _username = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _usernameFocus = FocusNode();

  _AuthStep _step = _AuthStep.signIn;
  bool _argsRead = false;
  bool _submitted = false;
  bool _passwordVisible = false;
  String? _reason;

  /// Something in the app needs an account and waits for the answer.
  bool _asked = false;

  /// The app opened on this page: it started with the welcome.
  bool _welcomed = false;

  /// Goes up with each refusal.
  int _fails = 0;

  /// What went wrong, next to the field it is about when there is one.
  String? _error;
  String? _emailError;
  String? _usernameError;

  Listenable get _beeListens => Listenable.merge([
        _email,
        _username,
        _emailFocus,
        _passwordFocus,
        _usernameFocus,
      ]);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_argsRead) return;
    _argsRead = true;
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is LoginRouteArgs) {
      _asked = true;
      _reason = args.reason;
      if (args.startOnSignUp) _step = _AuthStep.account;
    } else if (isGlassPhone(context)) {
      _welcomed = true;
      _step = _AuthStep.welcome;
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _username.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _usernameFocus.dispose();
    super.dispose();
  }

  bool get _busy => context.read<LoginBLoc>().state is LoginInProgress;

  void _go(_AuthStep step) => setState(() {
        _step = step;
        _submitted = false;
        _error = null;
        _emailError = null;
        _usernameError = null;
      });

  void _submit() {
    if (_busy) return;
    setState(() {
      _submitted = true;
      _error = null;
    });
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final bloc = context.read<LoginBLoc>();
    switch (_step) {
      case _AuthStep.welcome:
        break;
      case _AuthStep.signIn:
        bloc.add(LoginSubmitted(LoginEntity(
          email: _email.text.trim(),
          password: _password.text,
        )));
      case _AuthStep.account:
        _go(_AuthStep.username);
      case _AuthStep.username:
        bloc.add(RegisterSubmitted(RegisterEntity(
          username: _username.text.trim(),
          email: _email.text.trim(),
          password: _password.text,
        )));
    }
  }

  Future<void> _handleAuthState(BuildContext context, LoginState state) async {
    switch (state) {
      case LoginSucceeded(:final token, :final isNewAccount):
        await _enter(token, isNewAccount: isNewAccount);
      case GooglePasswordRequired(:final idToken, :final wrongPassword):
        final bloc = context.read<LoginBLoc>();
        final password = await showDialog<String>(
          context: context,
          builder: (_) => _ConnectGoogleDialog(wrongPassword: wrongPassword),
        );
        if (password != null && !bloc.isClosed) {
          bloc.add(GoogleTokenReceived(idToken, password: password));
        }
      case final LoginFailed failure:
        _showFailure(context.l10n, failure);
      case LoginIdle() || LoginInProgress():
        break;
    }
  }

  Future<void> _enter(String token, {required bool isNewAccount}) async {
    final navigator = Navigator.of(context);
    await context.read<AuthCubit>().signIn(token);
    // Opened by a gate: hand the result back so the caller resumes. At the
    // start of the app nobody waits for it, and Home lies underneath: a new
    // account goes to its first steps from here.
    if (navigator.canPop() && (_asked || !isNewAccount)) {
      navigator.pop(LoginOutcome(isNewAccount: isNewAccount));
    } else {
      unawaited(navigator.pushReplacementNamed(
        isNewAccount ? onboardingRouteName : '/',
      ));
    }
  }

  Future<void> _forgot() async {
    final token = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => ForgotPassword(email: _email.text.trim()),
      ),
    );
    if (token != null && mounted) await _enter(token, isNewAccount: false);
  }

  void _showFailure(AppLocalizations l10n, LoginFailed failure) {
    setState(() => _fails++);
    final server = failure.serverMessage;
    final taken = server?.contains('already exists') ?? false;
    if (failure.field == 'email') {
      _go(_AuthStep.account);
      setState(() => _emailError = taken ? l10n.authEmailTaken : server);
      _emailFocus.requestFocus();
    } else if (failure.field == 'username') {
      setState(() => _usernameError = taken ? l10n.authUsernameTaken : server);
      _usernameFocus.requestFocus();
    } else {
      setState(() => _error = server ?? _errorText(l10n, failure.kind));
    }
  }

  /// The eyes travel along with what is typed.
  Offset get _look {
    double along(TextEditingController text) =>
        (text.text.length / 24).clamp(0.0, 1.0) * 1.6 - .6;
    if (_emailFocus.hasFocus) return Offset(along(_email), .7);
    if (_usernameFocus.hasFocus) return Offset(along(_username), .5);
    return const Offset(.6, 0);
  }

  BeeEyes get _eyes => !_passwordFocus.hasFocus
      ? BeeEyes.open
      : _passwordVisible
          ? BeeEyes.peek
          : BeeEyes.shut;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final signIn = _step == _AuthStep.signIn;
    final canClose = Navigator.canPop(context);
    final back = _back;
    return PopScope(
      // Back from the second step returns to the first.
      canPop: back == null,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) back?.call();
      },
      child: BlocListener<LoginBLoc, LoginState>(
        listener: _handleAuthState,
        child: isGlassLook(context)
            ? _iosPage(l10n)
            : _page(l10n, signIn: signIn, canClose: canClose),
      ),
    );
  }

  /// On to the app without an account, where that is possible.
  VoidCallback? get _close =>
      Navigator.canPop(context) ? () => Navigator.of(context).pop() : null;

  /// To the question before, or to the welcome; null when the page is left.
  VoidCallback? get _back => switch (_step) {
        _AuthStep.username => () => _go(_AuthStep.account),
        _AuthStep.signIn || _AuthStep.account when _welcomed => () =>
            _go(_AuthStep.welcome),
        _ => null,
      };

  Widget _iosPage(AppLocalizations l10n) {
    final step = _step;
    final signIn = step == _AuthStep.signIn;
    final (title, subtitle) = switch (step) {
      _AuthStep.welcome || _AuthStep.signIn => (
          l10n.authWelcomeBack,
          _reason ?? l10n.authSignInSubtitle
        ),
      _AuthStep.account => (
          l10n.authCreateAccount,
          l10n.authCreateAccountSubtitle
        ),
      _AuthStep.username => (
          l10n.authChooseUsername,
          l10n.authChooseUsernameBody
        ),
    };
    // Never both at once: they share the form's key.
    return ColoredBox(
      color: HomeLook.background,
      child: IosStepTurn(
        step: step == _AuthStep.welcome ? 0 : 1,
        child: step == _AuthStep.welcome
            ? IosWelcome(
                onJoin: () => _go(_AuthStep.account),
                onSignIn: () => _go(_AuthStep.signIn),
                onClose: _close,
              )
            : ListenableBuilder(
                listenable: _beeListens,
                builder: (context, _) => IosAuthShell(
                  step: step.index,
                  title: title,
                  subtitle: subtitle,
                  progress: switch (step) {
                    _AuthStep.account => (1, 2),
                    _AuthStep.username => (2, 2),
                    _ => null,
                  },
                  languages: signIn,
                  art: (height) =>
                      IosAuthBee(size: height, look: _look, eyes: _eyes),
                  onBack: _back,
                  onClose: _close,
                  form: _iosForm(l10n),
                  footer: step == _AuthStep.username
                      ? null
                      : _SwitchPrompt(
                          prompt: signIn
                              ? l10n.authNoAccountPrompt
                              : l10n.authHaveAccountPrompt,
                          action: signIn ? l10n.authSignUp : l10n.authSignIn,
                          onTap: () => _go(
                              signIn ? _AuthStep.account : _AuthStep.signIn),
                        ),
                ),
              ),
      ),
    );
  }

  Widget _iosForm(AppLocalizations l10n) {
    final signIn = _step == _AuthStep.signIn;
    return AutofillGroup(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            IosShake(
              count: _fails,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _step == _AuthStep.username
                    ? [_usernameField(l10n)]
                    : [
                        _emailField(l10n),
                        const SizedBox(height: 10),
                        _passwordField(l10n, isNew: !signIn),
                      ],
              ),
            ),
            if (signIn)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: _forgotLink(l10n),
              ),
            if (_captcha() case final captcha?) captcha,
            // The room for it opens rather than jumps.
            AnimatedSize(
              duration: motionDuration(context, HomeLook.open),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: _error == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: EdgeInsets.only(
                          top: signIn ? 2 : 14, bottom: signIn ? 14 : 0),
                      child: AuthNotice(
                        icon: BootstrapIcons.exclamation_circle,
                        text: _error!,
                        isError: true,
                      ),
                    ),
            ),
            if (!signIn) const SizedBox(height: 20),
            _actions(l10n),
            if (_step != _AuthStep.username) const _GoogleSection(under: true),
          ],
        ),
      ),
    );
  }

  /// Cloudflare's check, where there is one: it takes no room until it wants
  /// something of the person.
  Widget? _captcha() => switch (context.read<LoginBLoc>().captcha) {
        null => null,
        final captcha => CaptchaView(
            key: const ValueKey('auth-captcha'),
            captcha: captcha,
            action: _step == _AuthStep.signIn || _step == _AuthStep.welcome
                ? CaptchaAction.login
                : CaptchaAction.register,
          ),
      };

  Widget _forgotLink(AppLocalizations l10n) => AuthLink(
        key: const ValueKey('auth-forgot'),
        text: l10n.authForgotPassword,
        onTap: _forgot,
      );

  Widget _page(AppLocalizations l10n,
          {required bool signIn, required bool canClose}) =>
      ListenableBuilder(
        listenable: _beeListens,
        builder: (context, form) => AuthShell(
          title: signIn ? l10n.authWelcomeBack : l10n.authCreateAccount,
          subtitle:
              signIn ? l10n.authSignInSubtitle : l10n.authCreateAccountSubtitle,
          stepping: !signIn,
          look: _look,
          eyes: _eyes,
          onClose: canClose ? () => Navigator.of(context).pop() : null,
          form: form!,
          footer: _SwitchPrompt(
            prompt:
                signIn ? l10n.authNoAccountPrompt : l10n.authHaveAccountPrompt,
            action: signIn ? l10n.authSignUp : l10n.authSignIn,
            onTap: () => _go(signIn ? _AuthStep.account : _AuthStep.signIn),
          ),
        ),
        child: AutofillGroup(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_reason case final reason?
                    when _step == _AuthStep.signIn) ...[
                  AuthNotice(icon: BootstrapIcons.lock, text: reason),
                  const SizedBox(height: 20),
                ],
                ...switch (_step) {
                  _AuthStep.welcome || _AuthStep.signIn => _signInFields(l10n),
                  _AuthStep.account => _accountFields(l10n),
                  _AuthStep.username => _usernameFields(l10n),
                },
                if (_captcha() case final captcha?) captcha,
                if (_error case final error?) ...[
                  const SizedBox(height: 16),
                  AuthNotice(
                    icon: BootstrapIcons.exclamation_circle,
                    text: error,
                    isError: true,
                  ),
                ],
                const SizedBox(height: 24),
                _actions(l10n),
              ],
            ),
          ),
        ),
      );

  AutovalidateMode get _validate => _submitted
      ? AutovalidateMode.onUserInteraction
      : AutovalidateMode.disabled;

  List<Widget> _signInFields(AppLocalizations l10n) => [
        const _GoogleSection(),
        _emailField(l10n),
        const SizedBox(height: 18),
        _passwordField(l10n, isNew: false),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: _forgotLink(l10n),
        ),
      ];

  List<Widget> _accountFields(AppLocalizations l10n) => [
        StepTitle(step: 1, total: 2, title: l10n.authYourAccount),
        const SizedBox(height: 24),
        const _GoogleSection(),
        _emailField(l10n),
        const SizedBox(height: 18),
        _passwordField(l10n, isNew: true),
      ];

  List<Widget> _usernameFields(AppLocalizations l10n) => [
        StepTitle(
          step: 2,
          total: 2,
          title: l10n.authChooseUsername,
          body: l10n.authChooseUsernameBody,
        ),
        const SizedBox(height: 24),
        _usernameField(l10n),
      ];

  Widget _usernameField(AppLocalizations l10n) => AuthField(
        key: const ValueKey('auth-username'),
        controller: _username,
        focusNode: _usernameFocus,
        autofocus: true,
        label: l10n.authUsername,
        hint: l10n.authUsernameHint,
        icon: BootstrapIcons.at,
        helper: l10n.authMinLengthHint,
        enough: authMinLength,
        errorText: _usernameError,
        autofillHints: const [AutofillHints.newUsername],
        action: TextInputAction.done,
        validator: (value) => _validateUsername(value, l10n),
        validate: _validate,
        onChanged: (_) {
          if (_usernameError != null) setState(() => _usernameError = null);
        },
        onSubmitted: (_) => _submit(),
      );

  Widget _emailField(AppLocalizations l10n) => AuthField(
        key: const ValueKey('auth-email'),
        controller: _email,
        focusNode: _emailFocus,
        label: l10n.authEmail,
        hint: l10n.authEmailHint,
        icon: BootstrapIcons.envelope,
        errorText: _emailError,
        keyboardType: TextInputType.emailAddress,
        autofillHints: const [AutofillHints.email],
        validator: (value) => validateEmail(value, l10n),
        validate: _validate,
        onChanged: (_) {
          if (_emailError != null) setState(() => _emailError = null);
        },
      );

  Widget _passwordField(AppLocalizations l10n, {required bool isNew}) =>
      AuthField(
        key: const ValueKey('auth-password'),
        controller: _password,
        focusNode: _passwordFocus,
        label: l10n.authPassword,
        hint: isNew ? l10n.authNewPasswordHint : l10n.authPasswordHint,
        icon: BootstrapIcons.lock,
        helper: isNew ? l10n.authMinLengthHint : null,
        enough: authMinLength,
        obscure: !_passwordVisible,
        suffix: PasswordEye(
          visible: _passwordVisible,
          onTap: () => setState(() => _passwordVisible = !_passwordVisible),
        ),
        action: TextInputAction.done,
        autofillHints: [
          isNew ? AutofillHints.newPassword : AutofillHints.password,
        ],
        validator: (value) => validatePassword(value, l10n),
        validate: _validate,
        onSubmitted: (_) => _submit(),
      );

  Widget _actions(AppLocalizations l10n) =>
      BlocSelector<LoginBLoc, LoginState, bool>(
        selector: (state) => state is LoginInProgress,
        builder: (context, busy) => switch (_step) {
          _ when isGlassLook(context) => AuthMainButton(
              text: switch (_step) {
                _AuthStep.welcome || _AuthStep.signIn => l10n.authSignIn,
                _AuthStep.account => l10n.authNext,
                _AuthStep.username => l10n.authCreateAccount,
              },
              busy: busy,
              onTap: _submit,
            ),
          _AuthStep.welcome || _AuthStep.signIn => AuthMainButton(
              text: l10n.authSignIn,
              busy: busy,
              onTap: _submit,
              expand: true,
            ),
          _AuthStep.account => Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AuthMainButton(
                  text: l10n.authNext, busy: busy, onTap: _submit),
            ),
          _AuthStep.username => Row(
              children: [
                CalmPill(
                  text: l10n.createBack,
                  tone: CalmPillTone.soft,
                  height: 48,
                  onTap: busy ? null : () => _go(_AuthStep.account),
                ),
                const Spacer(),
                Flexible(
                  flex: 4,
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: AuthMainButton(
                      text: l10n.authCreateAccount,
                      busy: busy,
                      onTap: _submit,
                    ),
                  ),
                ),
              ],
            ),
        },
      );
}

String _errorText(AppLocalizations l10n, LoginErrorKind kind) => switch (kind) {
      LoginErrorKind.invalidCredentials => l10n.authErrorInvalidCredentials,
      LoginErrorKind.registerFailed => l10n.authErrorRegisterFailed,
      LoginErrorKind.captcha => l10n.authErrorCaptcha,
      LoginErrorKind.google => l10n.authErrorGoogle,
      LoginErrorKind.network => l10n.authErrorNetwork,
    };

String? _validateUsername(String? value, AppLocalizations l10n) {
  final trimmed = value?.trim() ?? '';
  if (trimmed.isEmpty) return l10n.authUsernameRequired;
  if (trimmed.length < authMinLength) return l10n.authUsernameTooShort;
  // Usernames are public; an email address there would be too.
  if (trimmed.contains('@')) return l10n.authUsernameNotEmail;
  return null;
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(child: Divider(color: HomeLook.line)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: context.tokens.spaceMd),
          child: Text(
            context.l10n.authOr,
            style: HomeLook.text(15, color: HomeLook.muted),
          ),
        ),
        Expanded(child: Divider(color: HomeLook.line)),
      ],
    );
  }
}

/// "Continue with Google" over the email form. Apple and Reddit sign-in are
/// not offered: the server does not support them.
class _GoogleSection extends StatelessWidget {
  const _GoogleSection({this.under = false});

  /// Below the form instead of above it.
  final bool under;

  @override
  Widget build(BuildContext context) {
    final google = context.read<LoginBLoc>().google;
    if (google == null || !google.isAvailable) return const SizedBox.shrink();
    final gap = SizedBox(height: context.tokens.spaceLg);
    final button = BlocSelector<LoginBLoc, LoginState, bool>(
      selector: (state) => state is LoginInProgress,
      builder: (context, loading) => GoogleAuthButton(
        google: google,
        onPressed: loading
            ? null
            : () =>
                context.read<LoginBLoc>().add(const GoogleSignInRequested()),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: under
          ? [gap, const _OrDivider(), gap, button]
          : [button, gap, const _OrDivider(), gap],
    );
  }
}

/// Asks once for the BFilm password of the account that already uses the
/// Google account's email. Pops with the password, or null.
class _ConnectGoogleDialog extends StatefulWidget {
  const _ConnectGoogleDialog({required this.wrongPassword});

  final bool wrongPassword;

  @override
  State<_ConnectGoogleDialog> createState() => _ConnectGoogleDialogState();
}

class _ConnectGoogleDialogState extends State<_ConnectGoogleDialog> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (_password.text.isNotEmpty) Navigator.of(context).pop(_password.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      backgroundColor: AppColors.surface,
      scrollable: true,
      title: Text(l10n.authConnectGoogleTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.authConnectGoogleBody),
          SizedBox(height: context.tokens.spaceLg),
          TextField(
            controller: _password,
            autofocus: true,
            obscureText: true,
            autofillHints: const [AutofillHints.password],
            onSubmitted: (_) => _submit(),
            style: HomeLook.text(17, color: HomeLook.ink),
            decoration: authFieldDecoration(
              context,
              hint: l10n.authPasswordHint,
              icon: BootstrapIcons.lock,
              errorText:
                  widget.wrongPassword ? l10n.authErrorWrongPassword : null,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.profileCancel),
        ),
        TextButton(
          onPressed: _submit,
          child: Text(l10n.authConnectGoogleAction),
        ),
      ],
    );
  }
}

class _SwitchPrompt extends StatelessWidget {
  const _SwitchPrompt({
    required this.prompt,
    required this.action,
    required this.onTap,
  });

  final String prompt;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text(prompt, style: HomeLook.text(15, color: HomeLook.muted)),
          AuthLink(
            key: const ValueKey('auth-switch'),
            text: action,
            onTap: onTap,
          ),
        ],
      );
}
