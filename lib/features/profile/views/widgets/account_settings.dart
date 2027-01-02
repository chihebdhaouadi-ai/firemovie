import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/home_look.dart';
import '../../../../core/widgets/avatar_frame.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../find/data/movie.dart' show ServerFailure;
import '../../../home/views/widgets/calm/calm_controls.dart';
import '../../../home/views/widgets/calm/ios_parts.dart';
import '../../../../core/widgets/ios_glass.dart';
import '../../data/profile_models.dart';
import '../../data/profile_repository.dart';
import 'profile_edit_sheet.dart' show ChangePicture, ProfileEditSheet;

/// Everything about you that can be changed: a row each, with what it is now
/// at its end. Pictures open their picker; the rest open in place, one at a
/// time, and are saved with their own button.
class AccountSettings extends StatefulWidget {
  const AccountSettings({
    super.key,
    required this.profile,
    required this.repository,
    required this.onPhoto,
    required this.onCover,
    required this.onChanged,
    required this.onToken,
  });

  final UserProfile profile;
  final ProfileRepository repository;
  final ChangePicture onPhoto;
  final ChangePicture onCover;

  /// Loads the profile again and gives it back as it is now.
  final Future<UserProfile?> Function() onChanged;

  /// A new password ends the old token; this device goes on with the new one.
  final Future<void> Function(String token) onToken;

  @override
  State<AccountSettings> createState() => _AccountSettingsState();
}

enum _Row { photo, cover, name, bio, email, password }

class _AccountSettingsState extends State<AccountSettings> {
  late UserProfile _profile = widget.profile;

  /// Null until loaded; the other rows work without it.
  ({String email, bool hasPassword})? _account;
  _Row? _open;
  _Row? _saved;
  bool _busy = false;
  String? _error;

  /// The new value, and the current password where one is asked for.
  final _value = TextEditingController();
  final _password = TextEditingController();

  static final _name = RegExp(r'^[\p{L}\p{N}_.+-]{1,150}$', unicode: true);
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
  static const _minPassword = 6;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final account = await widget.repository.fetchAccount();
      if (mounted) setState(() => _account = account);
    } catch (_) {
      // Email and password stay closed; the next visit asks again.
    }
  }

  @override
  void dispose() {
    _value.dispose();
    _password.dispose();
    super.dispose();
  }

  void _toggle(_Row row) {
    if (_busy) return;
    setState(() {
      _open = _open == row ? null : row;
      _saved = null;
      _error = null;
      _password.clear();
      _value.text = switch (row) {
        _Row.name => _profile.username,
        _Row.bio => _profile.bio,
        _Row.email => _account?.email ?? '',
        _ => '',
      };
    });
  }

  Future<void> _picture(_Row row, ChangePicture change) async {
    if (_busy) return;
    final l10n = context.l10n;
    setState(() {
      _busy = true;
      _open = null;
      _saved = null;
      _error = null;
    });
    try {
      final changed = await change();
      if (!mounted) return;
      if (changed != null) {
        await widget.onChanged();
        if (!mounted) return;
        setState(() {
          _profile = changed;
          _saved = row;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _error = l10n.profileSaveFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// What is wrong with what is typed, before asking the server.
  String? _problem(AppLocalizations l10n, _Row row) {
    final value = _value.text.trim();
    return switch (row) {
      _Row.name when !_name.hasMatch(value) => l10n.settingsNameRules,
      _Row.email when !_email.hasMatch(value) => l10n.authEmailInvalid,
      _Row.password when _value.text.length < _minPassword =>
        l10n.authPasswordTooShort,
      _ when _asksPassword(row) && _password.text.isEmpty =>
        l10n.authPasswordRequired,
      _ => null,
    };
  }

  bool _asksPassword(_Row row) =>
      row == _Row.email ||
      (row == _Row.password && (_account?.hasPassword ?? true));

  Future<void> _save(_Row row) async {
    if (_busy) return;
    final l10n = context.l10n;
    final problem = _problem(l10n, row);
    setState(() {
      _error = problem;
      _busy = problem == null;
    });
    if (problem != null) return;
    final repository = widget.repository;
    final value = _value.text.trim();
    try {
      switch (row) {
        case _Row.name:
          await repository.saveName(value);
        case _Row.bio:
          await repository.saveBio(value);
        case _Row.email:
          await repository.saveEmail(value, password: _password.text);
        case _Row.password:
          await widget.onToken(await repository.savePassword(_value.text,
              current: _password.text));
        case _Row.photo || _Row.cover:
          return;
      }
      TextInput.finishAutofillContext();
      if (row == _Row.name || row == _Row.bio) {
        final now = await widget.onChanged();
        if (now != null) _profile = now;
      } else {
        await _load();
      }
      if (!mounted) return;
      setState(() {
        _open = null;
        _saved = row;
        _value.clear();
        _password.clear();
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = switch (error) {
            ServerFailure(code: 'wrong_password') => l10n.settingsWrongPassword,
            ServerFailure(code: 'username_taken') => l10n.settingsNameTaken,
            ServerFailure(code: 'username_invalid') => l10n.settingsNameRules,
            ServerFailure(code: 'email_taken') => l10n.settingsEmailTaken,
            ServerFailure(code: 'no_password') => l10n.settingsPasswordFirst,
            ServerFailure(code: 'throttled' || 'http_429') =>
              l10n.settingsTooMany,
            _ => l10n.profileSaveFailed,
          });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final account = _account;
    final rows = [
      _row(
        _Row.photo,
        l10n.settingsPhoto,
        onTap: () => _picture(_Row.photo, widget.onPhoto),
        end: AvatarFrame(
          size: 32,
          avatarUrl: _profile.avatarUrl,
          initial: _profile.username,
          backgroundColor: HomeLook.accent,
          ringWidth: 0,
        ),
      ),
      _row(_Row.cover, l10n.profileCoverLabel,
          onTap: () => _picture(_Row.cover, widget.onCover)),
      _row(_Row.name, l10n.settingsName, value: _profile.username),
      _row(_Row.bio, l10n.profileBioLabel, value: _profile.bio),
      _row(_Row.email, l10n.authEmail, value: account?.email ?? ''),
      _row(
        _Row.password,
        l10n.authPassword,
        value: account == null
            ? ''
            : account.hasPassword
                ? '••••••••'
                : l10n.settingsSetPassword,
      ),
    ];
    return Column(
      key: const Key('account-settings'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isGlassLook(context)) IosGroup(children: rows) else ...rows,
        if (_open == null)
          if (_error case final error?) _problemText(error),
      ],
    );
  }

  Widget _row(
    _Row row,
    String name, {
    String value = '',
    Widget? end,
    VoidCallback? onTap,
  }) {
    final open = _open == row;
    final ios = isGlassLook(context);
    // Without the account there is nothing to change about these yet.
    final waits =
        _account == null && (row == _Row.email || row == _Row.password);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CalmTap(
          key: Key('account-${row.name}'),
          onTap: waits ? null : onTap ?? () => _toggle(row),
          sinks: !isGlassLook(context),
          builder: (context, hovered) => Container(
            constraints: BoxConstraints(minHeight: ios ? 48 : 50),
            padding: EdgeInsets.symmetric(horizontal: ios ? 16 : 12),
            decoration: BoxDecoration(
              color: hovered || open
                  ? (ios ? HomeLook.fill : HomeLook.soft)
                  : null,
              borderRadius: BorderRadius.circular(ios ? 0 : 12),
            ),
            child: Row(
              children: [
                // Its own width, so the value ends at the row's end.
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 150),
                  child: Text(name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: ios
                          ? HomeLook.text(16, color: HomeLook.ink)
                          : HomeLook.text(15,
                              weight: FontWeight.w500, color: HomeLook.ink)),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: end ??
                        Text(
                          _saved == row
                              ? context.l10n.settingsSaved
                              : value.replaceAll('\n', ' '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: HomeLook.text(15,
                              color: _saved == row
                                  ? HomeLook.accent
                                  : HomeLook.muted),
                        ),
                  ),
                ),
                const SizedBox(width: 12),
                Icon(
                  onTap != null
                      ? iosIcon(
                          context, CupertinoIcons.camera, BootstrapIcons.camera)
                      : open
                          ? iosIcon(context, CupertinoIcons.chevron_up,
                              BootstrapIcons.chevron_up)
                          : iosIcon(context, CupertinoIcons.chevron_down,
                              BootstrapIcons.chevron_down),
                  size: ios ? 16 : 14,
                  color: HomeLook.muted,
                ),
              ],
            ),
          ),
        ),
        if (open) CalmReveal(child: _form(row)),
      ],
    );
  }

  Widget _form(_Row row) {
    final l10n = context.l10n;
    // Google alone opens this account: the email waits for a password.
    if (row == _Row.email && !(_account?.hasPassword ?? true)) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
        child: Text(l10n.settingsPasswordFirst,
            style: HomeLook.text(15, color: HomeLook.muted, height: 1.45)),
      );
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 2, 12, 16),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (row == _Row.password && _asksPassword(row))
              _field(_password, l10n.settingsCurrentPassword, row,
                  key: 'current', secret: true, first: true),
            switch (row) {
              _Row.bio => _field(_value, l10n.profileBioPrompt, row,
                  key: 'value',
                  lines: 5,
                  max: ProfileEditSheet.maxBio,
                  first: true),
              _Row.email => _field(_value, l10n.authEmail, row,
                  key: 'value', email: true, first: true),
              _Row.password => _field(_value, l10n.settingsNewPassword, row,
                  key: 'value',
                  secret: true,
                  fresh: true,
                  first: !_asksPassword(row)),
              _ => _field(_value, l10n.settingsName, row,
                  key: 'value', max: 150, first: true),
            },
            if (row == _Row.email)
              _field(_password, l10n.settingsCurrentPassword, row,
                  key: 'current', secret: true),
            if (_error case final error?) _problemText(error),
            if (row == _Row.password)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Text(l10n.settingsPasswordNote,
                    style: HomeLook.text(15, color: HomeLook.muted)),
              ),
            const SizedBox(height: 14),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: CalmPill(
                key: const Key('account-save'),
                text: l10n.profileSave,
                tone: CalmPillTone.ink,
                onTap: _busy ? null : () => _save(row),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _problemText(String text) => Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Semantics(
          liveRegion: true,
          child: Text(text,
              key: const Key('account-error'),
              style: HomeLook.text(15, color: AppColors.error)),
        ),
      );

  Widget _field(
    TextEditingController controller,
    String hint,
    _Row row, {
    required String key,
    bool secret = false,
    bool fresh = false,
    bool email = false,
    bool first = false,
    int lines = 1,
    int? max,
  }) {
    UnderlineInputBorder line(Color color, double width) =>
        UnderlineInputBorder(
            borderSide: BorderSide(color: color, width: width));
    return Semantics(
      label: hint,
      child: TextField(
        key: Key('account-field-$key'),
        controller: controller,
        autofocus: first,
        obscureText: secret,
        autocorrect: !secret && !email && lines > 1,
        enableSuggestions: lines > 1,
        keyboardType: email
            ? TextInputType.emailAddress
            : lines > 1
                ? TextInputType.multiline
                : null,
        autofillHints: [
          if (secret && fresh)
            AutofillHints.newPassword
          else if (secret)
            AutofillHints.password
          else if (email)
            AutofillHints.email,
        ],
        minLines: 1,
        maxLines: lines,
        maxLength: max,
        cursorColor: HomeLook.accent,
        style: HomeLook.text(17, color: HomeLook.ink, height: 1.45),
        onSubmitted: lines > 1 ? null : (_) => _save(row),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: HomeLook.text(17, color: HomeLook.muted),
          filled: false,
          counterText: '',
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
          border: line(HomeLook.line, 1),
          enabledBorder: line(HomeLook.line, 1),
          focusedBorder: line(HomeLook.accent, 1.5),
        ),
      ),
    );
  }
}
