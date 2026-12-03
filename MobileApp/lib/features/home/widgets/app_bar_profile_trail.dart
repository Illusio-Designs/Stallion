import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../constants/api_routes.dart';
import '../../../domain/user/user_provider.dart';
import '../../../routes/router_helper.dart';
import '../../../routes/routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';

/// App bar action: avatar → opens full-screen profile.
class AppBarProfileTrail extends ConsumerWidget {
  const AppBarProfileTrail({super.key});

  static String initialsFromFullName(String fullName) {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length >= 2) {
      final a = parts[0].isNotEmpty ? parts[0][0] : '';
      final b = parts[1].isNotEmpty ? parts[1][0] : '';
      return '$a$b'.toUpperCase();
    }
    final word = parts[0];
    if (word.length >= 2) {
      return word.substring(0, 2).toUpperCase();
    }
    return word.toUpperCase();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(userProvider).currentUser;
    final profileImage = user?.profileImage;
    final fullName = user?.fullName ?? '';
    final hasImage = profileImage != null && profileImage.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => RouterHelper.push(context, AppRoutes.profile.name),
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: SizedBox(
              width: 36,
              height: 36,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.grey200,
                ),
                child: ClipOval(
                  child: hasImage
                      ? Image.network(
                          '${ApiRoutes.profileImagePrefix}/$profileImage',
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => _InitialsAvatar(
                            initials: initialsFromFullName(fullName),
                          ),
                        )
                      : _InitialsAvatar(
                          initials: initialsFromFullName(fullName),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InitialsAvatar extends StatelessWidget {
  final String initials;

  const _InitialsAvatar({required this.initials});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.primary,
      child: Center(
        child: Text(
          initials,
          style: AppTypography.c1Bold.copyWith(color: AppColors.textOnPrimary),
        ),
      ),
    );
  }
}
