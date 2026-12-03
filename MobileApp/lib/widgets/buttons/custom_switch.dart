import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';

class CustomSwitch extends StatelessWidget {
  const CustomSwitch({super.key, required this.onChanged});
  final ValueNotifier<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Switch(
      activeTrackColor: AppColors.primary,
      thumbColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.primary100;
        }
        return AppColors.primary;
      }),
      trackOutlineColor: WidgetStateColor.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return AppColors.primary100;
        }
        return AppColors.primary;
      }),
      value: onChanged.value,
      onChanged: (value) {
        onChanged.value = value;
      },
      activeThumbColor: AppColors.primary100,
    );
  }
}
