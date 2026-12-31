import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../domain/auth/auth_provider.dart';
import '../../../routes/router_helper.dart';
import '../../../routes/routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../../utils/image_asset_paths.dart';
import '../../../widgets/legal_links.dart';
import '../../../widgets/snackbar/custom_snackbar.dart';

class LoginScreen extends HookConsumerWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final phoneController = useTextEditingController();
    final phoneFocusNode = useFocusNode();
    final selectedDialCode = useState('+91');
    final isLoading = useState(false);
    final phoneError = useState<String?>(null);
    final showContent = useState(false);

    final phoneLength = useListenable(phoneController).text.length;
    final canSubmit = phoneLength == 10 && !isLoading.value;
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final headerHeight =
        keyboardOpen ? screenHeight * 0.18 : screenHeight * 0.38;

    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showContent.value = true;
      });
      return null;
    }, const []);

    useEffect(() {
      void onFocusChange() {
        if (phoneFocusNode.hasFocus) phoneError.value = null;
      }

      phoneFocusNode.addListener(onFocusChange);
      return () => phoneFocusNode.removeListener(onFocusChange);
    }, [phoneFocusNode]);

    Future<void> sendOtp() async {
      final phoneNumber = phoneController.text.trim();

      if (phoneNumber.isEmpty) {
        phoneError.value = 'Please enter your phone number';
        return;
      }
      if (phoneNumber.length != 10) {
        phoneError.value = 'Enter a valid 10-digit phone number';
        return;
      }

      phoneFocusNode.unfocus();
      isLoading.value = true;
      try {
        final result = await ref
            .read(authProvider.notifier)
            .checkUserAndSendOtp(selectedDialCode.value, phoneNumber);

        if (result == null) {
          CustomSnackBar.showSnack(
            snackBarType: SnackBarType.success,
            message: 'OTP sent successfully',
          );
          if (context.mounted) {
            RouterHelper.push(context, AppRoutes.verifyOtp.name);
          }
        } else {
          phoneError.value = result;
          CustomSnackBar.showSnack(
            snackBarType: SnackBarType.error,
            message: result,
          );
        }
      } finally {
        isLoading.value = false;
      }
    }

    return Scaffold(
      backgroundColor: AppColors.surface,
      resizeToAvoidBottomInset: true,
      body: AnimatedOpacity(
        opacity: showContent.value ? 1 : 0,
        duration: const Duration(milliseconds: 400),
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 320),
              curve: Curves.easeOutCubic,
              height: headerHeight,
              width: double.infinity,
              child: const _WaveHeader(),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sign in',
                      style: AppTypography.h4Bold.copyWith(
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Enter your mobile number to continue',
                      style: AppTypography.b5Regular.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 32),
                    Text(
                      'Phone Number',
                      style: AppTypography.c1Medium.copyWith(
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    _PhoneRoundedField(
                      controller: phoneController,
                      focusNode: phoneFocusNode,
                      selectedDialCode: selectedDialCode.value,
                      errorText: phoneError.value,
                      onCountryCodeChanged: (code) {
                        selectedDialCode.value = code.dialCode ?? '+91';
                      },
                      onChanged: (_) {
                        if (phoneError.value != null) {
                          phoneError.value = null;
                        }
                      },
                      onSubmitted: (_) {
                        if (canSubmit) sendOtp();
                      },
                    ),
                    if (phoneError.value != null) ...[
                      const SizedBox(height: 8),
                      Text(
                        phoneError.value!,
                        style: AppTypography.c1Regular.copyWith(
                          color: AppColors.error,
                        ),
                      ),
                    ],
                    const SizedBox(height: 36),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: canSubmit ? sendOtp : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          disabledBackgroundColor: AppColors.grey200,
                          foregroundColor: AppColors.white100,
                          disabledForegroundColor: AppColors.grey500,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: isLoading.value
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: AppColors.white100,
                                ),
                              )
                            : Text(
                                'Continue',
                                style: AppTypography.b4Medium.copyWith(
                                  color: AppColors.white100,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Center(
                      child: Text(
                        'We\'ll send you a one-time verification code',
                        textAlign: TextAlign.center,
                        style: AppTypography.c1Regular.copyWith(
                          color: AppColors.textSubtle,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const LegalLinks(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WaveHeader extends StatelessWidget {
  const _WaveHeader();

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        const CustomPaint(painter: _WavePainter()),
        SafeArea(
          bottom: false,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.white100,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.black100.withAlpha(25),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Image.asset(
                    ImageAssetPaths.logoBig,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => Image.asset(
                      ImageAssetPaths.icon,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Stallion',
                  style: AppTypography.h5Bold.copyWith(
                    color: AppColors.white100,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _WavePainter extends CustomPainter {
  const _WavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.primary);

    final wave1 = Path()
      ..moveTo(0, size.height * 0.55)
      ..cubicTo(
        size.width * 0.25,
        size.height * 0.42,
        size.width * 0.55,
        size.height * 0.68,
        size.width,
        size.height * 0.48,
      )
      ..lineTo(size.width, 0)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(wave1, Paint()..color = AppColors.white10);

    final wave2 = Path()
      ..moveTo(0, size.height * 0.72)
      ..cubicTo(
        size.width * 0.3,
        size.height * 0.58,
        size.width * 0.7,
        size.height * 0.82,
        size.width,
        size.height * 0.62,
      )
      ..lineTo(size.width, 0)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(wave2, Paint()..color = AppColors.black20);

    final bottomWave = Path()
      ..moveTo(0, size.height * 0.82)
      ..cubicTo(
        size.width * 0.28,
        size.height * 0.72,
        size.width * 0.62,
        size.height * 0.98,
        size.width,
        size.height * 0.78,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(bottomWave, Paint()..color = AppColors.surface);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PhoneRoundedField extends HookWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final String selectedDialCode;
  final String? errorText;
  final ValueChanged<CountryCode> onCountryCodeChanged;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  const _PhoneRoundedField({
    required this.controller,
    required this.focusNode,
    required this.selectedDialCode,
    required this.errorText,
    required this.onCountryCodeChanged,
    required this.onChanged,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    final isFocused = useListenable(focusNode).hasFocus;
    final hasError = errorText != null;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: isFocused ? AppColors.primary50 : AppColors.grey50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: hasError
              ? AppColors.error
              : isFocused
              ? AppColors.primary
              : AppColors.grey200,
          width: isFocused || hasError ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          CountryCodePicker(
            onChanged: onCountryCodeChanged,
            padding: const EdgeInsets.only(left: 4),
            hideMainText: false,
            favorite: [selectedDialCode],
            showCountryOnly: true,
            initialSelection: 'IN',
            showFlag: true,
            flagWidth: 22,
            enabled: true,
            showDropDownButton: true,
            textStyle: AppTypography.b5Medium.copyWith(
              color: AppColors.text,
            ),
          ),
          Container(width: 1, height: 28, color: AppColors.grey200),
          Expanded(
            child: TextField(
              controller: controller,
              focusNode: focusNode,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.telephoneNumber],
              style: AppTypography.b3Medium.copyWith(
                color: AppColors.text,
                letterSpacing: 1.1,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(10),
              ],
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              decoration: InputDecoration(
                hintText: '98765 43210',
                hintStyle: AppTypography.b4Regular.copyWith(
                  color: AppColors.grey400,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
