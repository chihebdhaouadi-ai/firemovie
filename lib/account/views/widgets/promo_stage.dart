import 'package:flutter/foundation.dart';

export 'promo_stage_video.dart'
    if (dart.library.js_interop) 'promo_stage_web.dart';

/// The scenes of the sign-in promo, in the order they play. `web/promo/promo.js`
/// and the recording `assets/promo/login_promo.mp4` follow the same order, each
/// scene lasting equally long.
enum PromoScene { topFive, collections, challenge, take, debate, chat, join }

/// Whether the person asked their device for less motion. Read from the
/// platform: the web build turns `MediaQuery.disableAnimations` on for everyone.
bool get promoHoldsStill =>
    PlatformDispatcher.instance.accessibilityFeatures.disableAnimations;

/// What the promo shows, shared by the moving picture and the words over it.
class PromoPlayer extends ChangeNotifier {
  PromoScene _scene = PromoScene.topFive;
  PromoScene get scene => _scene;

  bool _playing = !promoHoldsStill;
  bool get playing => _playing;

  /// Goes up each time a person picks a scene, so the picture knows to follow.
  int _picks = 0;
  int get picks => _picks;

  void pick(PromoScene scene) {
    _scene = scene;
    _picks++;
    notifyListeners();
  }

  void toggle() {
    _playing = !_playing;
    notifyListeners();
  }

  /// The picture moved on by itself.
  void reached(PromoScene scene) {
    if (scene == _scene) return;
    _scene = scene;
    notifyListeners();
  }
}
