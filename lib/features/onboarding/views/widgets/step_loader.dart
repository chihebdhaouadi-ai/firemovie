import 'package:flutter/material.dart';

import '../../../../core/l10n_context.dart';
import '../../../../core/widgets/brand.dart';
import '../../../home/views/widgets/calm/calm_controls.dart';

/// The bee while a step loads, a way to try again when it fails.
class StepLoader<T> extends StatelessWidget {
  const StepLoader({
    super.key,
    required this.future,
    required this.builder,
    required this.onRetry,
  });

  final Future<T> future;
  final Widget Function(BuildContext context, T data) builder;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 48),
              child: Center(child: BeeLoader()),
            );
          }
          final data = snapshot.data;
          if (snapshot.hasError || data == null) {
            return CalmEmpty(
              text: context.l10n.onboardingLoadFailed,
              action: context.l10n.reviewRetry,
              onAction: onRetry,
            );
          }
          return builder(context, data);
        },
      );
}
