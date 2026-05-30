import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AmbientShadow extends StatelessWidget {
  const AmbientShadow({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: AppColors.ambientShadow,
            blurRadius: 40,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}
