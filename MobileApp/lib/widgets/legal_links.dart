import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../constants/constants.dart';
import '../theme/app_colors.dart';
import '../theme/text_styles.dart';
import 'snackbar/custom_snackbar.dart';

/// Privacy policy and account deletion links, opened in the browser.
class LegalLinks extends StatelessWidget {
  const LegalLinks({super.key});

  Future<void> _open(String url) async {
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse(url),
        mode: LaunchMode.externalApplication,
      );
    } on PlatformException {
      opened = false;
    }
    if (!opened) {
      CustomSnackBar.showSnack(
        snackBarType: SnackBarType.error,
        message: 'Could not open $url',
      );
    }
  }

  Widget _link(String text, String url) {
    return TextButton(
      onPressed: () => _open(url),
      child: Text(
        text,
        style: AppTypography.c1Medium.copyWith(color: AppColors.primary),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Wrap(
        alignment: WrapAlignment.center,
        children: [
          _link('Privacy Policy', privacyPolicyUrl),
          _link('Delete Account', deleteAccountUrl),
        ],
      ),
    );
  }
}
