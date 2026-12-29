import 'package:flutter/material.dart';

import '../../../../core/widgets/shimmer_loading.dart';

/// A part of the profile on its way.
class ProfileLoading extends StatelessWidget {
  const ProfileLoading({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.only(top: 8, bottom: 24),
        child: ShimmerLoading(LoadingShape.posters),
      );
}
