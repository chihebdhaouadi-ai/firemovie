import 'package:flutter/material.dart';

import '../../../../core/widgets/brand.dart';

/// A part of the profile on its way.
class ProfileLoading extends StatelessWidget {
  const ProfileLoading({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 56),
        child: Center(child: BeeLoader()),
      );
}
