import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:flutter/foundation.dart';
import 'package:web/web.dart' as web;

import 'evening_reminder.dart';

/// Phones' browsers only show notices of apps that were installed, so there it
/// is not offered.
EveningReminder deviceReminder() => globalContext.has('Notification') &&
        switch (defaultTargetPlatform) {
          TargetPlatform.iOS || TargetPlatform.android => false,
          _ => true,
        }
    ? _BrowserReminder()
    : const NoReminder();

/// A browser has nobody to keep the notice: the open page waits for its time.
class _BrowserReminder implements EveningReminder {
  Timer? _timer;

  @override
  bool get available => true;

  @override
  bool get needsApp => true;

  @override
  Future<bool> allow() async {
    if (web.Notification.permission == 'granted') return true;
    final answer = await web.Notification.requestPermission().toDart;
    return answer.toDart == 'granted';
  }

  @override
  Future<void> plan(DateTime at,
      {required String title, required String body}) async {
    _timer?.cancel();
    final wait = at.difference(DateTime.now());
    if (wait.isNegative) return;
    _timer = Timer(wait, () {
      // In front of the page the bucket says it itself.
      if (!web.document.hidden || web.Notification.permission != 'granted') {
        return;
      }
      web.Notification(
        title,
        web.NotificationOptions(
            body: body, icon: '/icons/Icon-192.png', tag: 'popcorn'),
      ).onclick = ((web.Event _) => web.window.focus()).toJS;
    });
  }

  @override
  Future<void> cancel() async => _timer?.cancel();
}
