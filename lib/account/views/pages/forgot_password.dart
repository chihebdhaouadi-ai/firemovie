import 'dart:async';

import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/ios_motion.dart';
import '../../../core/l10n_context.dart';
import '../../../core/motion.dart';
import '../../../core/theme/home_look.dart';
import '../../../core/widgets/bee_face.dart';
import '../../../core/widgets/ios_glass.dart';
import '../../../core/widgets/ios_scene.dart';
import '../../../features/home/views/widgets/calm/calm_controls.dart';
import '../../../l10n/app_localizations.dart';
import '../../blocs/password_reset_cubit.dart';
import '../../data/password_reset_repo.dart';
import '../widgets/auth_parts.dart';
import '../widgets/auth_shell.dart';
import '../widgets/code_field.dart';
import '../widgets/ios_auth_shell.dart';

/// A new password for someone who forgot theirs: the email, the code sent
/// there, then the password. Pops with the token to sign in with.
class ForgotPassword extends StatelessWidget {
  const ForgotPassword({super.key, this.email = '', this.repository});

  /// Already typed on the sign-in page.
  final String email;
  final PasswordResetRepo? repository;

  @override
  Widget build(BuildContext context) {
    // Read here: it cannot be while the cubit is created.
    final language = Localizations.localeOf(context).languageCode;
    return BlocProvider(
      create: (_) => PasswordResetCubit(
        repository ?? PasswordResetRepo(),
        language: language,
      ),
      child: _ForgotPassword(email: email),
    );
  }
}

class _ForgotPassword extends StatefulWidget {
  const _ForgotPassword({required this.email});

  final String email;

  @override
  State<_ForgotPassword> createState() => _ForgotPasswordState();
}

class _ForgotPasswordState extends State<_ForgotPassword> {
  final _formKey = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.email);
  final _code = TextEditingController();
  final _password = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  bool _submitted = false;
  bool _visible = false;

  PasswordResetCubit get _cubit => context.read<PasswordResetCubit>();

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    _password.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _submitted = true);
    if (!(_formKey.currentState?.validate() ?? false)) return;
    switch (_cubit.state.step) {
      case ResetStep.email:
        unawaited(_cubit.send(_email.text.trim()));
      case ResetStep.code:
        if (_code.text.length == CodeField.length) {
          unawaited(_cubit.check(_code.text));
        }
      case ResetStep.password:
        unawaited(_cubit.save(_password.text));
      case ResetStep.done:
        break;
    }
  }

  Future<void> _changed(BuildContext context, PasswordResetState state) async {
    // Each question starts afresh.
    setState(() => _submitted = false);
    if (state.step == ResetStep.done) {
      TextInput.finishAutofillContext();
      FocusScope.of(context).unfocus();
      final navigator = Navigator.of(context);
      if (IosMotion.on(context)) {
        unawaited(HapticFeedback.mediumImpact());
        // Time to see that it worked.
        await Future<void>.delayed(const Duration(milliseconds: 1500));
        if (!mounted) return;
      }
      navigator.pop(state.token);
    }
  }

  void _refused(BuildContext context, PasswordResetState state) {
    // A wrong code is typed again, not corrected.
    if (state.step == ResetStep.code && state.error == ResetError.badCode) {
      _code.clear();
    }
  }

  @override
  Widget build(BuildContext context) => MultiBlocListener(
        listeners: [
          BlocListener<PasswordResetCubit, PasswordResetState>(
            listenWhen: (old, now) => old.step != now.step,
            listener: _changed,
          ),
          BlocListener<PasswordResetCubit, PasswordResetState>(
            listenWhen: (old, now) => old.fails != now.fails,
            listener: _refused,
          ),
        ],
        child: BlocBuilder<PasswordResetCubit, PasswordResetState>(
          builder: (context, state) => PopScope(
            canPop:
                state.step == ResetStep.email || state.step == ResetStep.done,
            onPopInvokedWithResult: (popped, _) {
              if (!popped && !state.busy) _cubit.back();
            },
            child: ListenableBuilder(
              listenable:
                  Listenable.merge([_email, _emailFocus, _passwordFocus]),
              builder: (context, form) => isGlassLook(context)
                  ? _iosPage(context, state)
                  : _page(context, state),
            ),
          ),
        ),
      );

  (String, String) _words(AppLocalizations l10n, PasswordResetState state) =>
      switch (state.step) {
        ResetStep.email => (l10n.authForgotTitle, l10n.authForgotBody),
        ResetStep.code => (l10n.authCodeTitle, l10n.authCodeBody(state.email)),
        ResetStep.password => (
            l10n.authNewPasswordTitle,
            l10n.authNewPasswordBody
          ),
        ResetStep.done => (l10n.authNewPasswordDone, ''),
      };

  Offset get _look => _emailFocus.hasFocus
      ? Offset((_email.text.length / 24).clamp(0.0, 1.0) * 1.6 - .6, .7)
      : const Offset(.6, 0);

  BeeEyes get _eyes => !_passwordFocus.hasFocus
      ? BeeEyes.open
      : _visible
          ? BeeEyes.peek
          : BeeEyes.shut;

  Widget _iosPage(BuildContext context, PasswordResetState state) {
    final (title, body) = _words(context.l10n, state);
    return IosAuthShell(
      step: state.step.index,
      progress: state.step == ResetStep.done ? null : (state.step.index + 1, 3),
      title: title,
      subtitle: body,
      // There is room for it, and it says what will happen.
      foldsSubtitle: false,
      art: (height) => switch (state.step) {
        ResetStep.code => IosScene('ios_mail', height: height),
        ResetStep.done => IosScene('ios_done', height: height),
        _ => IosAuthBee(size: height, look: _look, eyes: _eyes),
      },
      onBack: state.step == ResetStep.done
          ? null
          : () => Navigator.of(context).maybePop(),
      form: _form(context, state),
    );
  }

  Widget _page(BuildContext context, PasswordResetState state) {
    final (title, body) = _words(context.l10n, state);
    return AuthShell(
      title: title,
      subtitle: '',
      stepping: true,
      look: _look,
      eyes: _eyes,
      onClose: () => Navigator.of(context).pop(),
      footer: const SizedBox.shrink(),
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(body, style: HomeLook.text(17, height: 1.45)),
          const SizedBox(height: 24),
          _form(context, state),
        ],
      ),
    );
  }

  Widget _form(BuildContext context, PasswordResetState state) {
    final l10n = context.l10n;
    final ios = isGlassLook(context);
    if (state.step == ResetStep.done) return const SizedBox.shrink();
    final save = AuthMainButton(
      text: switch (state.step) {
        ResetStep.email => l10n.authForgotSend,
        ResetStep.code => l10n.authNext,
        _ => l10n.authNewPasswordSave,
      },
      busy: state.busy,
      onTap: _submit,
    );
    return AutofillGroup(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            IosShake(
              count: state.fails,
              child: switch (state.step) {
                ResetStep.email => _emailField(l10n),
                ResetStep.code => CodeField(
                    controller: _code,
                    label: l10n.authCodeLabel,
                    wrong: state.error == ResetError.badCode,
                    enabled: !state.busy,
                    onChanged: _cubit.typed,
                    onDone: (_) => _submit(),
                  ),
                _ => _passwordField(l10n),
              },
            ),
            // The room for it opens rather than jumps.
            AnimatedSize(
              duration: motionDuration(context, HomeLook.open),
              curve: Curves.easeOutCubic,
              alignment: Alignment.topCenter,
              child: state.error == null
                  ? const SizedBox(width: double.infinity)
                  : Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: AuthNotice(
                        icon: BootstrapIcons.exclamation_circle,
                        text: switch (state.error!) {
                          ResetError.badCode => l10n.authCodeWrong,
                          ResetError.tooMany => l10n.authResetTooMany,
                          ResetError.unavailable => l10n.authResetUnavailable,
                          ResetError.network => l10n.authErrorNetwork,
                        },
                        isError: true,
                      ),
                    ),
            ),
            const SizedBox(height: 20),
            if (ios)
              save
            else
              Row(
                children: [
                  CalmPill(
                    text: l10n.createBack,
                    tone: CalmPillTone.soft,
                    height: 48,
                    onTap: state.busy
                        ? null
                        : () => Navigator.of(context).maybePop(),
                  ),
                  const Spacer(),
                  Flexible(
                    flex: 4,
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: save,
                    ),
                  ),
                ],
              ),
            if (state.step == ResetStep.code)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Center(
                  child: AuthLink(
                    key: const ValueKey('auth-code-again'),
                    text: state.wait > 0
                        ? l10n.authCodeAgainIn(state.wait)
                        : l10n.authCodeAgain,
                    onTap: state.wait > 0 || state.busy
                        ? null
                        : () {
                            _code.clear();
                            unawaited(_cubit.sendAgain());
                          },
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  AutovalidateMode get _validate => _submitted
      ? AutovalidateMode.onUserInteraction
      : AutovalidateMode.disabled;

  Widget _emailField(AppLocalizations l10n) => AuthField(
        key: const ValueKey('auth-email'),
        controller: _email,
        focusNode: _emailFocus,
        autofocus: widget.email.isEmpty,
        label: l10n.authEmail,
        hint: l10n.authEmailHint,
        icon: BootstrapIcons.envelope,
        keyboardType: TextInputType.emailAddress,
        action: TextInputAction.done,
        autofillHints: const [AutofillHints.email],
        validator: (value) => validateEmail(value, l10n),
        validate: _validate,
        onChanged: (_) => _cubit.typed(),
        onSubmitted: (_) => _submit(),
      );

  Widget _passwordField(AppLocalizations l10n) => AuthField(
        key: const ValueKey('auth-password'),
        controller: _password,
        focusNode: _passwordFocus,
        autofocus: true,
        label: l10n.authPassword,
        hint: l10n.authNewPasswordHint,
        icon: BootstrapIcons.lock,
        helper: l10n.authMinLengthHint,
        enough: authMinLength,
        obscure: !_visible,
        suffix: PasswordEye(
          visible: _visible,
          onTap: () => setState(() => _visible = !_visible),
        ),
        action: TextInputAction.done,
        autofillHints: const [AutofillHints.newPassword],
        validator: (value) => validatePassword(value, l10n),
        validate: _validate,
        onChanged: (_) => _cubit.typed(),
        onSubmitted: (_) => _submit(),
      );
}
