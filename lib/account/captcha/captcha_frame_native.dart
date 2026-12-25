import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../core/api_config.dart';

/// The platforms `webview_flutter` runs on.
bool get captchaFrameSupported => switch (defaultTargetPlatform) {
      TargetPlatform.iOS ||
      TargetPlatform.android ||
      TargetPlatform.macOS =>
        true,
      _ => false,
    };

/// `captcha.html` of the hosted web app in a web view: Turnstile checks the
/// address of the page it is on, so the page cannot come from the app itself.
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
  final _web = WebViewController();

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final page = Uri.parse('${ApiConfig.webUrl}/captcha.html')
        .replace(queryParameters: widget.query);
    try {
      await _web.setJavaScriptMode(JavaScriptMode.unrestricted);
      // Not possible on a Mac, where the page is given the form's colour.
      if (defaultTargetPlatform != TargetPlatform.macOS) {
        await _web.setBackgroundColor(Colors.transparent);
      }
      await _web.addJavaScriptChannel('CaptchaApp',
          onMessageReceived: (message) => _tell(message.message));
      await _web.setNavigationDelegate(NavigationDelegate(
        onNavigationRequest: (request) {
          if (!request.isMainFrame || request.url == '$page') {
            return NavigationDecision.navigate;
          }
          // Cloudflare's own links, such as its privacy page.
          final link = Uri.tryParse(request.url);
          if (link != null && link.isScheme('https')) {
            unawaited(launchUrl(link, mode: LaunchMode.externalApplication));
          }
          return NavigationDecision.prevent;
        },
        onHttpError: (error) {
          if (error.request?.uri == page) _failed('page');
        },
        onWebResourceError: (error) {
          if (error.isForMainFrame ?? false) _failed('page');
        },
      ));
      await _web.loadRequest(page);
    } on Object catch (error) {
      debugPrint('The captcha page did not open: $error');
      _failed('page');
    }
  }

  void _failed(String code) =>
      _tell(jsonEncode({'captcha': 'error', 'code': code}));

  void _tell(String message) {
    if (mounted) widget.onMessage(message);
  }

  @override
  Widget build(BuildContext context) => WebViewWidget(controller: _web);
}
