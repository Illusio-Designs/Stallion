import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/text_styles.dart';

class PressableButton extends StatefulWidget {
  const PressableButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.enabled = true,
    this.borderRadius = 12,
    this.isLoading = false,
  });
  final String text;
  final VoidCallback onPressed;
  final bool enabled;
  final double borderRadius;
  final bool isLoading;

  @override
  State<PressableButton> createState() => _PressableButtonState();
}

class _PressableButtonState extends State<PressableButton>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _offsetAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 150),
      vsync: this,
    );
    _offsetAnimation = Tween<double>(begin: 6, end: 0.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleTap() {
    if (!widget.enabled) return;

    _animationController.forward().then((_) {
      Future.delayed(const Duration(milliseconds: 100), () {
        widget.onPressed();
        _animationController.reverse();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _handleTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: SizedBox(
              height: 60,
              child: Stack(
                fit: StackFit.expand,
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          widget.borderRadius,
                        ),
                        border: const Border(
                          bottom: BorderSide(
                            color: AppColors.grey400,
                            width: 2,
                          ),
                          right: BorderSide(color: AppColors.grey400, width: 2),
                          top: BorderSide(color: AppColors.grey400, width: 2),
                          left: BorderSide(color: AppColors.grey400, width: 2),
                        ),
                      ),
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _offsetAnimation,
                    builder: (context, child) {
                      return Positioned.fill(
                        top: -(_offsetAnimation.value),
                        right: _offsetAnimation.value,
                        bottom: _offsetAnimation.value,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(
                              widget.borderRadius,
                            ),
                            color: widget.enabled
                                ? AppColors.primary
                                : AppColors.primary100,
                          ),
                          padding: const EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 20,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              widget.isLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        color: AppColors.textOnPrimary,
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Text(
                                      widget.text,
                                      style: AppTypography.b4Medium.copyWith(
                                        color: AppColors.white100,
                                      ),
                                    ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
