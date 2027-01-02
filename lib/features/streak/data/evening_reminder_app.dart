import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'evening_reminder.dart';

EveningReminder deviceReminder() => switch (defaultTargetPlatform) {
      TargetPlatform.iOS => const _PhoneReminder(),
      _ => const NoReminder(),
    };

/// The iPhone keeps the notice itself and shows it whether the app is open or
/// not (`EveningReminder` in `ios/Runner/AppDelegate.swift`).
class _PhoneReminder implements EveningReminder {
  const _PhoneReminder();

  static const _channel = MethodChannel('bfilm/evening_reminder');

  @override
  bool get available => true;

  @override
  bool get needsApp => false;

  @override
  Future<bool> allow() async {
    try {
      return await _channel.invokeMethod<bool>('allow') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<void> plan(DateTime at,
          {required String title, required String body}) =>
      _tell('plan', {
        'year': at.year,
        'month': at.month,
        'day': at.day,
        'hour': at.hour,
        'minute': at.minute,
        'title': title,
        'body': body,
      });

  @override
  Future<void> cancel() => _tell('cancel');

  Future<void> _tell(String what, [Object? details]) async {
    try {
      await _channel.invokeMethod<void>(what, details);
    } on MissingPluginException {
      // An app built before the reminder was there.
    } on PlatformException {
      // No notice then; the bucket still says it in the app.
    }
  }
}
