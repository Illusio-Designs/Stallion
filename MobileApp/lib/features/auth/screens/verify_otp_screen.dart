import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../constants/user_roles.dart';
import '../../../domain/auth/auth_provider.dart';
import '../../../domain/order/order_provider.dart';
import '../../../domain/user/user_provider.dart';
import '../../../routes/router_helper.dart';
import '../../../routes/routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../../utils/image_asset_paths.dart';
import '../../../widgets/snackbar/custom_snackbar.dart';

class VerifyOtpScreen extends HookConsumerWidget {
  const VerifyOtpScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final otpControllers = List.generate(6, (_) => useTextEditingController());
    final focusNodes = List.generate(6, (_) => useFocusNode());
    final isLoading = useState(false);
    final resendSeconds = useState(30);
    final isResending = useState(false);
    final showContent = useState(false);
    final autoSubmitScheduled = useRef(false);
    final otpFilledCount = useState(0);

    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final screenHeight = MediaQuery.sizeOf(context).height;
    final headerHeight =
        keyboardOpen ? screenHeight * 0.18 : screenHeight * 0.38;
    final canVerify = otpFilledCount.value == 6 && !isLoading.value;

    void updateOtpCount() {
      otpFilledCount.value = otpControllers.where((c) => c.text.isNotEmpty).length;
    }

    void clearOtpFields() {
      for (final c in otpControllers) {
        c.clear();
      }
      autoSubmitScheduled.value = false;
      updateOtpCount();
      focusNodes[0].requestFocus();
    }

    String getOtp() => otpControllers.map((c) => c.text).join();

    useEffect(() {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showContent.value = true;
        focusNodes[0].requestFocus();
      });
      return null;
    }, const []);

    useEffect(() {
      final timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (resendSeconds.value > 0) {
          resendSeconds.value = resendSeconds.value - 1;
        }
      });
      return timer.cancel;
    }, const []);

    Future<void> verifyAndLogin() async {
      final otp = getOtp();
      if (otp.length != 6) {
        CustomSnackBar.showSnack(
          snackBarType: SnackBarType.error,
          message: 'Please enter the complete OTP',
        );
        return;
      }

      isLoading.value = true;
      try {
        final result = await ref
            .read(authProvider.notifier)
            .verifyOtpAndLogin(otp);

        if (result == null) {
          TextInput.finishAutofillContext(shouldSave: false);
          await ref.read(userProvider.notifier).getCurrentUser();
          final role = ref.read(userProvider).role;
          if (role == null || !allowedRoles.contains(role)) {
            await ref.read(authProvider.notifier).logout();
            CustomSnackBar.showSnack(
              snackBarType: SnackBarType.error,
              message: role == null
                  ? 'This account is not authorized to use this app.'
                  : '${role.value} is not authorized to use this app.',
              maxLines: 2,
            );
            return;
          }
          await ref.read(orderProvider.notifier).loadOrders();
          CustomSnackBar.showSnack(
            snackBarType: SnackBarType.success,
            message: 'Login successful',
          );
          if (context.mounted) {
            RouterHelper.pushReplace(context, AppRoutes.home.name);
          }
        } else {
          clearOtpFields();
          CustomSnackBar.showSnack(
            snackBarType: SnackBarType.error,
            message: result,
            maxLines: 2,
          );
        }
      } finally {
        isLoading.value = false;
        autoSubmitScheduled.value = false;
      }
    }

    void applyOtpDigits(String raw) {
      final digits = raw.replaceAll(RegExp(r'\D'), '');
      if (digits.isEmpty) return;

      for (var i = 0; i < 6; i++) {
        otpControllers[i].text = i < digits.length ? digits[i] : '';
      }
      updateOtpCount();

      if (digits.length >= 6) {
        focusNodes[5].unfocus();
        if (!isLoading.value && !autoSubmitScheduled.value) {
          autoSubmitScheduled.value = true;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted) verifyAndLogin();
          });
        }
      } else {
        focusNodes[digits.length.clamp(0, 5)].requestFocus();
      }
    }

    void onOtpChanged(String value, int index) {
      final digits = value.replaceAll(RegExp(r'\D'), '');
      if (digits.length > 1) {
        applyOtpDigits(digits);
        return;
      }

      if (digits.isNotEmpty) {
        otpControllers[index].text = digits;
        updateOtpCount();
        if (index < 5) {
          focusNodes[index + 1].requestFocus();
        } else {
          focusNodes[index].unfocus();
          if (getOtp().length == 6 &&
              !isLoading.value &&
              !autoSubmitScheduled.value) {
            autoSubmitScheduled.value = true;
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) verifyAndLogin();
            });
          }
        }
      }
    }

    void onOtpDeleted(String value, int index) {
      if (value.isEmpty) {
        updateOtpCount();
        if (index > 0) {
          focusNodes[index - 1].requestFocus();
        }
      }
    }

    Future<void> resendCode() async {
      if (resendSeconds.value > 0 || isResending.value) return;
      isResending.value = true;
      final result = await ref.read(authProvider.notifier).resendOtp();
      isResending.value = false;
      if (result == null) {
        resendSeconds.value = 30;
        clearOtpFields();
        CustomSnackBar.showSnack(
          snackBarType: SnackBarType.success,
          message: 'OTP resent successfully',
        );
      } else {
        CustomSnackBar.showSnack(
          snackBarType: SnackBarType.error,
          message: result,
        );
      }
    }

    final canResend = resendSeconds.value <= 0 && !isResending.value;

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
              child: _WaveHeader(compact: keyboardOpen),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(28, 8, 28, 24),
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                child: AutofillGroup(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Verify OTP',
                        style: AppTypography.h4Bold.copyWith(
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Enter the 6-digit code sent to your phone',
                        style: AppTypography.b5Regular.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        'One-time code',
                        style: AppTypography.c1Medium.copyWith(
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 12),
                      LayoutBuilder(
                        builder: (context, box) {
                          const spacing = 8.0;
                          final boxSize = ((box.maxWidth - spacing * 5) / 6)
                              .clamp(40.0, 52.0);
                          return Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(
                              6,
                              (index) => _OtpRoundedBox(
                                size: boxSize,
                                controller: otpControllers[index],
                                focusNode: focusNodes[index],
                                enableAutofill: index == 0,
                                onChanged: (value) => onOtpChanged(value, index),
                                onDeleted: (value) => onOtpDeleted(value, index),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 36),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: FilledButton(
                          onPressed: canVerify ? verifyAndLogin : null,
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
                                  'Verify',
                                  style: AppTypography.b4Medium.copyWith(
                                    color: canVerify
                                        ? AppColors.white100
                                        : AppColors.grey500,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Center(
                        child: TextButton(
                          onPressed: canResend ? resendCode : null,
                          child: isResending.value
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : Text(
                                  canResend
                                      ? 'Resend code'
                                      : 'Resend code in ${resendSeconds.value}s',
                                  style: AppTypography.b5Medium.copyWith(
                                    color: canResend
                                        ? AppColors.primary
                                        : AppColors.grey500,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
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
  final bool compact;

  const _WaveHeader({required this.compact});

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
                AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeOutCubic,
                  width: compact ? 56 : 72,
                  height: compact ? 56 : 72,
                  padding: EdgeInsets.all(compact ? 10 : 12),
                  decoration: BoxDecoration(
                    color: AppColors.white100,
                    borderRadius: BorderRadius.circular(compact ? 14 : 18),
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
                ClipRect(
                  child: AnimatedAlign(
                    duration: const Duration(milliseconds: 240),
                    curve: Curves.easeOutCubic,
                    heightFactor: compact ? 0 : 1,
                    alignment: Alignment.topCenter,
                    child: AnimatedOpacity(
                      opacity: compact ? 0 : 1,
                      duration: const Duration(milliseconds: 180),
                      child: Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Text(
                          'Stallion',
                          style: AppTypography.h5Bold.copyWith(
                            color: AppColors.white100,
                          ),
                        ),
                      ),
                    ),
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

class _OtpRoundedBox extends HookWidget {
  final double size;
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool enableAutofill;
  final void Function(String) onChanged;
  final void Function(String) onDeleted;

  const _OtpRoundedBox({
    required this.size,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onDeleted,
    this.enableAutofill = false,
  });

  @override
  Widget build(BuildContext context) {
    final isFocused = useListenable(focusNode).hasFocus;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isFocused ? AppColors.primary50 : AppColors.grey50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isFocused ? AppColors.primary : AppColors.grey200,
          width: isFocused ? 1.5 : 1,
        ),
      ),
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        expands: true,
        maxLines: null,
        minLines: null,
        textAlign: TextAlign.center,
        textAlignVertical: TextAlignVertical.center,
        keyboardType: TextInputType.number,
        textInputAction:
            enableAutofill ? TextInputAction.done : TextInputAction.next,
        maxLength: enableAutofill ? 6 : 1,
        autofillHints:
            enableAutofill ? const [AutofillHints.oneTimeCode] : null,
        enableSuggestions: false,
        scrollPadding: EdgeInsets.zero,
        style: AppTypography.h5Bold.copyWith(
          color: AppColors.text,
          height: 1,
        ),
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        decoration: const InputDecoration(
          counterText: '',
          isCollapsed: true,
          border: InputBorder.none,
          contentPadding: EdgeInsets.zero,
        ),
        onChanged: (value) {
          if (value.isNotEmpty) {
            onChanged(value);
          } else {
            onDeleted(value);
          }
        },
      ),
    );
  }
}
