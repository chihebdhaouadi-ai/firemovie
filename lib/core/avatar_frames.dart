import 'dart:ui' show Offset;

/// Key of the frame every user starts with (the "Newcomer" cadre).
const defaultFrameKey = 'bronze';

/// Frames that ship with the app (`assets/lottie/frame_<key>.json`).
const knownFrameKeys = {
  'bronze',
  'gold',
  'explorer',
  'debater',
  'legend',
  'gotham',
  'wizarding',
  'tribute',
};

/// [key] when the app has that frame, otherwise the default one, so a frame
/// added on the server before the app knows it never breaks an avatar.
String frameKeyOrDefault(String? key) =>
    knownFrameKeys.contains(key) ? key! : defaultFrameKey;

/// Where the photo sits inside a frame's artwork: the opening's centre and
/// radius, as fractions of the artwork's square canvas.
///
/// The painted frames (Gotham, Wizarding) were measured from their alpha
/// channel: the centre comes from a circle fit to the ring's inner edge, and
/// the radius is set so the photo reaches just under that edge all the way
/// round. A slightly too-big photo hides under the ring; a too-small one
/// leaves a visible gap, so the measurement errs big.
typedef FrameOpening = ({double cx, double cy, double radius});

FrameOpening frameOpening(String key) => switch (key) {
      'gotham' => (cx: 0.474, cy: 0.462, radius: 0.392),
      'wizarding' => (cx: 0.5045, cy: 0.4703, radius: 0.372),
      // Drawn in code: gold ring centred, inner edge at 150/512.
      'tribute' => (cx: 0.5, cy: 0.5, radius: 0.2969),
      // Vector frames are drawn centred, with the ring at 1/1.8 of the art.
      _ => (cx: 0.5, cy: 0.5, radius: 0.5 / 1.8),
    };

/// Size of the frame artwork for an avatar of [avatarSize], so the opening
/// exactly wraps the photo.
double frameArtSize(String key, double avatarSize) =>
    avatarSize / (2 * frameOpening(key).radius);

/// How far to move the artwork (in logical pixels) so the opening's centre
/// lands on the photo's centre.
Offset frameArtShift(String key, double avatarSize) {
  final o = frameOpening(key);
  final art = frameArtSize(key, avatarSize);
  return Offset((0.5 - o.cx) * art, (0.5 - o.cy) * art);
}

/// Whether the frame's artwork paints its own inner edge, so the thin ring
/// around the photo would only peek through its soft, see-through spots.
bool framePaintsEdge(String key) =>
    key == 'gotham' || key == 'wizarding' || key == 'tribute';
