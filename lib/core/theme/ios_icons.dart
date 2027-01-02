import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';

import '../widgets/ios_glass.dart';

/// The icon to draw for [icon]: its Cupertino match in the iPhone and iPad
/// app, itself everywhere else and where there is none. Widgets that are
/// handed an icon (pills, rows of a menu, a post's buttons) ask here, so the
/// places that use them keep naming one icon.
IconData platformIcon(BuildContext context, IconData icon) =>
    isGlassLook(context) ? _cupertino[icon] ?? icon : icon;

final _cupertino = <IconData, IconData>{
  BootstrapIcons.archive: CupertinoIcons.archivebox,
  BootstrapIcons.arrow_counterclockwise: CupertinoIcons.arrow_uturn_left,
  BootstrapIcons.arrow_repeat: CupertinoIcons.arrow_2_circlepath,
  BootstrapIcons.at: CupertinoIcons.at,
  BootstrapIcons.bar_chart: CupertinoIcons.chart_bar,
  BootstrapIcons.bell: CupertinoIcons.bell,
  BootstrapIcons.bell_slash: CupertinoIcons.bell_slash,
  BootstrapIcons.bookmark: CupertinoIcons.bookmark,
  BootstrapIcons.bookmark_fill: CupertinoIcons.bookmark_fill,
  BootstrapIcons.box_arrow_right: CupertinoIcons.square_arrow_right,
  BootstrapIcons.camera: CupertinoIcons.camera,
  BootstrapIcons.camera_video: CupertinoIcons.videocam,
  BootstrapIcons.card_text: CupertinoIcons.doc_text,
  BootstrapIcons.chat: CupertinoIcons.chat_bubble,
  BootstrapIcons.chat_left_text: CupertinoIcons.text_bubble,
  BootstrapIcons.chat_square_text: CupertinoIcons.text_bubble,
  BootstrapIcons.check2: CupertinoIcons.checkmark_alt,
  BootstrapIcons.check_circle_fill: CupertinoIcons.checkmark_circle_fill,
  BootstrapIcons.check_lg: CupertinoIcons.checkmark_alt,
  BootstrapIcons.chevron_down: CupertinoIcons.chevron_down,
  BootstrapIcons.chevron_right: CupertinoIcons.chevron_forward,
  BootstrapIcons.chevron_up: CupertinoIcons.chevron_up,
  BootstrapIcons.clipboard: CupertinoIcons.doc_on_clipboard,
  BootstrapIcons.collection: CupertinoIcons.square_stack,
  BootstrapIcons.copy: CupertinoIcons.doc_on_doc,
  BootstrapIcons.dash_lg: CupertinoIcons.minus,
  BootstrapIcons.emoji_smile: CupertinoIcons.smiley,
  BootstrapIcons.envelope: CupertinoIcons.envelope,
  BootstrapIcons.envelope_open: CupertinoIcons.envelope_open,
  BootstrapIcons.eraser: CupertinoIcons.text_badge_xmark,
  BootstrapIcons.exclamation_lg: CupertinoIcons.exclamationmark,
  BootstrapIcons.eye: CupertinoIcons.eye,
  BootstrapIcons.eye_slash_fill: CupertinoIcons.eye_slash_fill,
  BootstrapIcons.film: CupertinoIcons.film,
  BootstrapIcons.flag: CupertinoIcons.flag,
  BootstrapIcons.funnel: CupertinoIcons.slider_horizontal_3,
  BootstrapIcons.funnel_fill: CupertinoIcons.slider_horizontal_3,
  BootstrapIcons.globe2: CupertinoIcons.globe,
  BootstrapIcons.heart: CupertinoIcons.heart,
  BootstrapIcons.heart_fill: CupertinoIcons.heart_fill,
  BootstrapIcons.image: CupertinoIcons.photo,
  BootstrapIcons.info_circle: CupertinoIcons.info_circle,
  BootstrapIcons.info_lg: CupertinoIcons.info,
  BootstrapIcons.link_45deg: CupertinoIcons.link,
  BootstrapIcons.lock_fill: CupertinoIcons.lock_fill,
  BootstrapIcons.paperclip: CupertinoIcons.plus,
  BootstrapIcons.pencil: CupertinoIcons.pencil,
  BootstrapIcons.pencil_square: CupertinoIcons.square_pencil,
  BootstrapIcons.people: CupertinoIcons.person_2,
  BootstrapIcons.person: CupertinoIcons.person,
  BootstrapIcons.person_check:
      CupertinoIcons.person_crop_circle_badge_checkmark,
  BootstrapIcons.person_plus: CupertinoIcons.person_badge_plus,
  BootstrapIcons.pin_angle: CupertinoIcons.pin,
  BootstrapIcons.pin_angle_fill: CupertinoIcons.pin_fill,
  BootstrapIcons.plus_lg: CupertinoIcons.plus,
  BootstrapIcons.question_circle: CupertinoIcons.question_circle,
  BootstrapIcons.reply: CupertinoIcons.reply,
  BootstrapIcons.search: CupertinoIcons.search,
  BootstrapIcons.send: CupertinoIcons.paperplane,
  BootstrapIcons.send_fill: CupertinoIcons.arrow_up,
  BootstrapIcons.shuffle: CupertinoIcons.shuffle,
  BootstrapIcons.slash_circle: CupertinoIcons.nosign,
  BootstrapIcons.three_dots_vertical: CupertinoIcons.ellipsis,
  BootstrapIcons.trash: CupertinoIcons.trash,
  BootstrapIcons.trash3: CupertinoIcons.trash,
  BootstrapIcons.trophy: CupertinoIcons.rosette,
  BootstrapIcons.x_lg: CupertinoIcons.xmark,
};
