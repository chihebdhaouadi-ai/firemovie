import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/ios_motion.dart';
import '../../../core/motion.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/home_look.dart';

/// Six boxes for the code from an email. It is one text field underneath, so
/// pasting and the phone's own suggestion of the code work.
class CodeField extends StatefulWidget {
  const CodeField({
    super.key,
    required this.controller,
    required this.label,
    required this.onDone,
    this.onChanged,
    this.wrong = false,
    this.enabled = true,
  });

  static const length = 6;

  final TextEditingController controller;
  final String label;

  /// All six are there.
  final ValueChanged<String> onDone;
  final VoidCallback? onChanged;
  final bool wrong;
  final bool enabled;

  @override
  State<CodeField> createState() => _CodeFieldState();
}

class _CodeFieldState extends State<CodeField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    // Once the question before is gone, and its field with it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _changed(String text) {
    widget.onChanged?.call();
    if (text.length == CodeField.length) widget.onDone(text);
  }

  @override
  Widget build(BuildContext context) => Semantics(
        label: widget.label,
        // Digits are read from the left in every language.
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Stack(
            children: [
              ExcludeSemantics(
                child: ListenableBuilder(
                  listenable: Listenable.merge([widget.controller, _focus]),
                  builder: (context, _) => Row(
                    children: [
                      for (var i = 0; i < CodeField.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(child: _box(context, i)),
                      ],
                    ],
                  ),
                ),
              ),
              // Over the boxes and unseen: only the boxes are drawn.
              Positioned.fill(
                child: TextField(
                  key: const ValueKey('auth-code'),
                  controller: widget.controller,
                  focusNode: _focus,
                  readOnly: !widget.enabled,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  inputFormatters: const [_Digits()],
                  onChanged: _changed,
                  showCursor: false,
                  enableInteractiveSelection: true,
                  style: const TextStyle(color: Color(0x00000000)),
                  expands: true,
                  maxLines: null,
                  minLines: null,
                  decoration: const InputDecoration(
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _box(BuildContext context, int index) {
    final text = widget.controller.text;
    final digit = index < text.length ? text[index] : null;
    final next = _focus.hasFocus &&
        widget.enabled &&
        index == text.length.clamp(0, CodeField.length - 1);
    return AnimatedContainer(
      duration: calmMotion(const Duration(milliseconds: 200)),
      height: MediaQuery.textScalerOf(context).scale(56).clamp(56, 88),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: HomeLook.soft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          width: 1.5,
          color: widget.wrong
              ? AppColors.error
              : next
                  ? HomeLook.accent
                  : HomeLook.soft,
        ),
      ),
      child: IosPop(
        on: digit,
        from: .6,
        child: Text(
          digit ?? '',
          style: HomeLook.text(24,
              weight: FontWeight.w600, color: HomeLook.ink, height: 1.1),
        ),
      ),
    );
  }
}

/// Six digits at most, whatever was pasted around them; those of Arabic
/// keyboards count too.
class _Digits extends TextInputFormatter {
  const _Digits();

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    final digits = StringBuffer();
    for (final rune in newValue.text.runes) {
      final digit = switch (rune) {
        >= 0x30 && <= 0x39 => rune - 0x30,
        >= 0x660 && <= 0x669 => rune - 0x660,
        >= 0x6F0 && <= 0x6F9 => rune - 0x6F0,
        >= 0xFF10 && <= 0xFF19 => rune - 0xFF10,
        _ => null,
      };
      if (digit != null && digits.length < CodeField.length) {
        digits.write(digit);
      }
    }
    final text = digits.toString();
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
