import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

const captchaFrameSupported = true;

/// `web/captcha.html` in a frame.
class CaptchaFrame extends StatefulWidget {
  const CaptchaFrame({
    required super.key,
    required this.query,
    required this.onMessage,
  });

  final Map<String, String> query;
  final ValueChanged<String> onMessage;

  @override
  State<CaptchaFrame> createState() => _CaptchaFrameState();
}

class _CaptchaFrameState extends State<CaptchaFrame> {
  web.HTMLIFrameElement? _frame;
  late final StreamSubscription<web.MessageEvent> _messages;

  @override
  void initState() {
    super.initState();
    _messages = web.window.onMessage.listen((event) {
      // First: the windows of other sites, such as Google's, must not be touched.
      if (event.origin != web.window.location.origin) return;
      final frame = _frame?.contentWindow;
      if (frame == null || !event.source.strictEquals(frame).toDart) return;
      final data = event.data.dartify();
      if (data is String) widget.onMessage(data);
    });
  }

  @override
  void dispose() {
    unawaited(_messages.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HtmlElementView.fromTagName(
        tagName: 'iframe',
        onElementCreated: (element) {
          _frame = element as web.HTMLIFrameElement
            ..src = Uri(path: 'captcha.html', queryParameters: widget.query)
                .toString()
            ..title = 'Cloudflare Turnstile'
            ..style.border = '0'
            ..style.width = '100%'
            ..style.height = '100%';
        },
      );
}
