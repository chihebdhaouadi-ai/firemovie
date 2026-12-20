import 'package:bootstrap_icons/bootstrap_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/luxe_palette.dart';

/// A circular trailing action that shows a "+" to add, or an animated "Added"
/// check when the film is already present in the target.
class AddButton extends StatefulWidget {
  const AddButton({
    super.key,
    required this.onPressed,
    this.added = false,
    this.processing = false,
    this.semanticsLabel,
  });

  final VoidCallback? onPressed;
  final bool added;
  final bool processing;
  final String? semanticsLabel;

  @override
  State<AddButton> createState() => _AddButtonState();
}

class _AddButtonState extends State<AddButton> {
  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final enabled = widget.onPressed != null;
    final added = widget.added;

    // Outlined "+" until added; added fills with ink and shows a check.
    final backgroundColor = added ? LuxeColors.text : LuxeColors.surface;
    final foreground = added ? LuxeColors.bg : LuxeColors.text;

    return Semantics(
      button: enabled && !added,
      enabled: enabled && !added,
      label: widget.semanticsLabel ?? context.l10n.findActionAdd,
      child: AnimatedContainer(
        duration: context.motion(tokens.durationBase),
        curve: Curves.easeOut,
        constraints: const BoxConstraints.tightFor(
          width: 40,
          height: 40,
        ),
        decoration: BoxDecoration(
          color: backgroundColor,
          shape: BoxShape.circle,
          border: added ? null : Border.all(color: LuxeColors.hair),
        ),
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: (enabled && !added)
                ? () {
                    HapticFeedback.lightImpact();
                    widget.onPressed!();
                  }
                : null,
            child: Center(
              child: AnimatedSwitcher(
                duration: context.motion(tokens.durationFast),
                child: widget.processing
                    ? SizedBox(
                        key: ValueKey('processing'),
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: foreground,
                        ),
                      )
                    : added
                        ? Icon(
                            BootstrapIcons.check_lg,
                            key: ValueKey('added'),
                            size: 18,
                            color: foreground,
                          )
                        : Icon(
                            BootstrapIcons.plus_lg,
                            key: ValueKey('add'),
                            size: 18,
                            color: enabled ? foreground : LuxeColors.muted,
                          ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
