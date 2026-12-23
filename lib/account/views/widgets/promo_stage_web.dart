import 'dart:async';
import 'dart:js_interop';

import 'package:flutter/material.dart';
import 'package:web/web.dart' as web;

import '../../../core/widgets/bee_face.dart';
import 'promo_stage.dart' show PromoPlayer, PromoScene;

/// The promo's picture on the web: the live 3D page `web/promo/`, where the bee
/// watches the pointer and shuts its eyes for the password.
class PromoStage extends StatefulWidget {
  const PromoStage({
    super.key,
    required this.player,
    required this.eyes,
    this.wordsHeight = 0,
  });

  final PromoPlayer player;
  final BeeEyes eyes;

  /// Kept free at the bottom of the picture for the words drawn over it.
  final double wordsHeight;

  @override
  State<PromoStage> createState() => _PromoStageState();
}

class _PromoStageState extends State<PromoStage> {
  web.HTMLIFrameElement? _frame;
  StreamSubscription<web.MessageEvent>? _messages;
  bool _ready = false;
  bool _failed = false;
  int _picks = 0;
  bool _playing = true;

  @override
  void initState() {
    super.initState();
    _picks = widget.player.picks;
    widget.player.addListener(_sync);
    _messages = web.window.onMessage.listen(_hear);
  }

  @override
  void didUpdateWidget(PromoStage old) {
    super.didUpdateWidget(old);
    if (old.eyes != widget.eyes) _sendEyes();
  }

  @override
  void dispose() {
    widget.player.removeListener(_sync);
    unawaited(_messages?.cancel());
    super.dispose();
  }

  void _hear(web.MessageEvent event) {
    if (event.origin != web.window.location.origin) return;
    final data = event.data.dartify();
    if (data is! Map || !mounted) return;
    switch (data['promo']) {
      case 'ready':
        _ready = true;
        _sendEyes();
        _sync();
      case 'scene':
        final index = (data['scene'] as num).toInt();
        widget.player.reached(PromoScene.values[index]);
      case 'failed':
        setState(() => _failed = true);
    }
  }

  void _send(Map<String, Object> message) {
    if (!_ready) return;
    _frame?.contentWindow
        ?.postMessage(message.jsify(), web.window.location.origin.toJS);
  }

  void _sync() {
    if (!_ready) return;
    final player = widget.player;
    if (player.playing != _playing) {
      _playing = player.playing;
      _send({'promo': 'play', 'on': _playing});
    }
    if (player.picks != _picks) {
      _picks = player.picks;
      _send({'promo': 'go', 'scene': player.scene.index});
    }
  }

  void _sendEyes() => _send({
        'promo': 'eyes',
        'shut': switch (widget.eyes) {
          BeeEyes.open => [0, 0],
          BeeEyes.shut => [1, 1],
          BeeEyes.peek => [1, 0],
        },
      });

  @override
  Widget build(BuildContext context) {
    if (_failed) {
      // No WebGL: the first scene, as a picture.
      return Padding(
        padding: EdgeInsets.only(bottom: widget.wordsHeight),
        child: Image.asset('assets/promo/login_promo.jpg',
            fit: BoxFit.cover, excludeFromSemantics: true),
      );
    }
    return ExcludeSemantics(
      child: HtmlElementView.fromTagName(
        tagName: 'iframe',
        onElementCreated: (element) {
          _frame = element as web.HTMLIFrameElement
            ..src = 'promo/index.html?cap=${widget.wordsHeight.round()}'
            ..tabIndex = -1
            ..ariaHidden = 'true'
            ..style.border = '0'
            ..style.width = '100%'
            ..style.height = '100%'
            // Taps and swipes belong to the page around it.
            ..style.pointerEvents = 'none';
        },
      ),
    );
  }
}
