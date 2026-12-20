import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';

/// Reveals engagement counts on pointer hover or keyboard focus.
class ProfileTileOverlay extends StatefulWidget {
  const ProfileTileOverlay(
      {super.key,
      required this.likes,
      required this.comments,
      required this.child});
  final int likes, comments;
  final Widget child;

  @override
  State<ProfileTileOverlay> createState() => _ProfileTileOverlayState();
}

class _ProfileTileOverlayState extends State<ProfileTileOverlay> {
  bool _hover = false, _focus = false;
  @override
  Widget build(BuildContext context) => MouseRegion(
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: Focus(
          canRequestFocus: false,
          onFocusChange: (value) => setState(() => _focus = value),
          child: Stack(fit: StackFit.expand, children: [
            widget.child,
            if (_hover || _focus)
              IgnorePointer(
                  child: ColoredBox(
                      color: const Color(0x99000000),
                      child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(BootstrapIcons.heart_fill,
                                color: Colors.white, size: 18),
                            Text(' ${widget.likes}',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700)),
                            const SizedBox(width: 16),
                            const Icon(BootstrapIcons.chat,
                                color: Colors.white, size: 18),
                            Text(' ${widget.comments}',
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700)),
                          ]))),
          ]),
        ),
      );
}
