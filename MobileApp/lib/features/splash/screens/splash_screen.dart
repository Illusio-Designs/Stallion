import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

import '../../../constants/user_roles.dart';
import '../../../data/repo/city_repo.dart';
import '../../../data/repo/country_repo.dart';
import '../../../data/repo/state_repo.dart';
import '../../../data/repo/zone_repo.dart';
import '../../../domain/auth/auth_provider.dart';
import '../../../domain/checkins/checkin_provider.dart';
import '../../../domain/order/order_provider.dart';
import '../../../domain/parties/party_provider.dart';
import '../../../domain/services/shared_pref_service.dart';
import '../../../domain/target/target_provider.dart';
import '../../../domain/user/user_provider.dart';
import '../../../routes/router_helper.dart';
import '../../../routes/routes.dart';
import '../../../theme/app_colors.dart';
import '../../../theme/text_styles.dart';
import '../../../utils/get_it_instance.dart';
import '../../../utils/image_asset_paths.dart';
import '../../../utils/logger.dart';

class SplashScreen extends StatefulHookConsumerWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  double _progress = 0;
  bool _showContent = false;

  @override
  void initState() {
    super.initState();
    logger.d('SplashScreen initState');
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _showContent = true);
      _getData(context);
    });
  }

  void _updateProgress(double progress) {
    if (!mounted) return;
    setState(() => _progress = progress.clamp(0.0, 1.0));
  }

  Future<void> _getData(BuildContext context) async {
    try {
      _updateProgress(0.08);

      final sharedPrefService = getIt.get<SharedPrefService>();
      final accessToken = await sharedPrefService.getAccessToken();

      if (accessToken.isEmpty) {
        _updateProgress(1.0);
        await Future<void>.delayed(const Duration(milliseconds: 400));
        if (context.mounted) {
          RouterHelper.go(context, AppRoutes.signin.name);
        }
        return;
      }

      _updateProgress(0.2);
      final tokenValid = await ref.read(authProvider.notifier).checkToken();

      if (!tokenValid && context.mounted) {
        _updateProgress(1.0);
        await Future<void>.delayed(const Duration(milliseconds: 400));
        if (!context.mounted) return;
        RouterHelper.go(context, AppRoutes.signin.name);
        return;
      }

      _updateProgress(0.35);
      await ref.read(userProvider.notifier).getCurrentUser();
      final role = ref.read(userProvider).role;

      if (role == null || !allowedRoles.contains(role)) {
        await ref.read(authProvider.notifier).logout();
        if (context.mounted) {
          _updateProgress(1.0);
          await Future<void>.delayed(const Duration(milliseconds: 400));
          if (!context.mounted) return;
          RouterHelper.go(context, AppRoutes.signin.name);
        }
        return;
      }

      _updateProgress(0.5);
      await Future.wait<void>([
        ref.read(orderProvider.notifier).loadOrders(),
        ref.read(partyProvider.notifier).loadParties(),
      ]);

      final salesmanId = ref.read(userProvider).salesman?.salesmanId ?? '';
      if (salesmanId.isNotEmpty) {
        _updateProgress(0.68);
        await Future.wait([
          ref.read(checkinProvider.notifier).loadCheckins(salesmanId),
          ref.read(targetProvider.notifier).loadTargets(salesmanId),
        ]);
      }

      _updateProgress(0.82);
      final country = await getIt.get<CountryRepo>().getCountries();
      if (country.isNotEmpty) {
        final state = await getIt.get<StateRepo>().getStates(country.first.id);
        if (state.isNotEmpty) {
          final city = await getIt.get<CityRepo>().getCities(state.first.id);
          if (city.isNotEmpty) {
            await getIt.get<ZoneRepo>().getZones(city.first.id);
          }
        }
      }

      _updateProgress(1.0);

      if (context.mounted) {
        await Future<void>.delayed(const Duration(milliseconds: 350));
        if (accessToken.isNotEmpty && context.mounted) {
          RouterHelper.go(context, AppRoutes.home.name);
        } else {
          if (!context.mounted) return;
          RouterHelper.go(context, AppRoutes.signin.name);
        }
      }
    } catch (_) {
      if (context.mounted) {
        _updateProgress(1.0);
        await Future<void>.delayed(const Duration(milliseconds: 400));
        if (!context.mounted) return;
        RouterHelper.go(context, AppRoutes.signin.name);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final logoController = useAnimationController(
      duration: const Duration(milliseconds: 900),
    );
    final pulseController = useAnimationController(
      duration: const Duration(milliseconds: 1400),
    );

    final logoScale = useAnimation(
      Tween<double>(begin: 0.6, end: 1.0).animate(
        CurvedAnimation(parent: logoController, curve: Curves.elasticOut),
      ),
    );
    final logoOpacity = useAnimation(
      Tween<double>(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(
          parent: logoController,
          curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
        ),
      ),
    );
    final pulseScale = useAnimation(
      Tween<double>(begin: 1.0, end: 1.06).animate(
        CurvedAnimation(parent: pulseController, curve: Curves.easeInOut),
      ),
    );

    useEffect(() {
      logoController.forward();
      pulseController.repeat(reverse: true);
      return null;
    }, const []);

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const CustomPaint(painter: _SplashWavePainter()),
          ..._buildFloatingOrbs(),
          SafeArea(
            child: AnimatedOpacity(
              opacity: _showContent ? 1 : 0,
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOut,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Spacer(flex: 3),
                    Column(
                      children: [
                        Opacity(
                          opacity: logoOpacity,
                          child: Transform.scale(
                            scale: logoScale * pulseScale,
                            child: _LogoBadge(
                              onTap: () {
                                logoController
                                  ..reset()
                                  ..forward();
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        AnimatedOpacity(
                          opacity: logoOpacity,
                          duration: const Duration(milliseconds: 300),
                          child: Text(
                            'Stallion',
                            textAlign: TextAlign.center,
                            style: AppTypography.h3Bold.copyWith(
                              color: AppColors.textOnPrimary,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        AnimatedOpacity(
                          opacity: logoOpacity,
                          duration: const Duration(milliseconds: 300),
                          child: Text(
                            'Sales management, simplified',
                            textAlign: TextAlign.center,
                            style: AppTypography.b5Regular.copyWith(
                              color: AppColors.white80,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(flex: 2),
                    _LoadingSection(progress: _progress),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildFloatingOrbs() {
    return const [
      _FloatingOrb(
        size: 180,
        top: -40,
        right: -50,
        color: AppColors.white05,
        duration: Duration(seconds: 6),
      ),
      _FloatingOrb(
        size: 120,
        bottom: 120,
        left: -30,
        color: AppColors.white10,
        duration: Duration(seconds: 5),
        reverse: true,
      ),
      _FloatingOrb(
        size: 80,
        top: 180,
        left: 24,
        color: AppColors.white05,
        duration: Duration(seconds: 4),
      ),
    ];
  }
}

class _LogoBadge extends StatelessWidget {
  final VoidCallback onTap;

  const _LogoBadge({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 108,
        height: 108,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppColors.black100.withValues(alpha: 0.2),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Image.asset(
          ImageAssetPaths.logoBig,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) =>
              Image.asset(ImageAssetPaths.icon, fit: BoxFit.contain),
        ),
      ),
    );
  }
}

class _LoadingSection extends HookWidget {
  final double progress;

  const _LoadingSection({required this.progress});

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: progress),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
      builder: (context, animatedValue, _) {
        return SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              const _InteractiveLoadingIndicator(),
              const SizedBox(height: 20),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                switchInCurve: Curves.easeOut,
                switchOutCurve: Curves.easeIn,
                transitionBuilder: (child, animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position:
                          Tween<Offset>(
                            begin: const Offset(0, 0.25),
                            end: Offset.zero,
                          ).animate(
                            CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOutCubic,
                            ),
                          ),
                      child: child,
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _InteractiveLoadingIndicator extends HookWidget {
  const _InteractiveLoadingIndicator();

  static const int _dotCount = 5;

  @override
  Widget build(BuildContext context) {
    final controller = useAnimationController(
      duration: const Duration(milliseconds: 1400),
    );

    useEffect(() {
      controller.repeat();
      return null;
    }, const []);

    return SizedBox(
      width: 72,
      height: 72,
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _OrbitingDotsPainter(
              progress: controller.value,
              dotCount: _dotCount,
            ),
          );
        },
      ),
    );
  }
}

class _OrbitingDotsPainter extends CustomPainter {
  final double progress;
  final int dotCount;

  _OrbitingDotsPainter({required this.progress, required this.dotCount});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.34;

    final ringPaint = Paint()
      ..color = AppColors.white20
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, radius, ringPaint);

    for (var i = 0; i < dotCount; i++) {
      final phase = (progress + i / dotCount) % 1.0;
      final angle = phase * 2 * math.pi - math.pi / 2;
      final dotOffset = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );

      final pulse = (math.sin(phase * 2 * math.pi) + 1) / 2;
      final dotRadius = 3.5 + pulse * 2.5;
      final opacity = 0.35 + pulse * 0.65;

      canvas.drawCircle(
        dotOffset,
        dotRadius,
        Paint()..color = AppColors.textOnPrimary.withValues(alpha: opacity),
      );
    }

    final corePulse = (math.sin(progress * 4 * math.pi) + 1) / 2;
    canvas.drawCircle(
      center,
      4 + corePulse * 2,
      Paint()
        ..color = AppColors.textOnPrimary.withValues(
          alpha: 0.5 + corePulse * 0.5,
        ),
    );
  }

  @override
  bool shouldRepaint(covariant _OrbitingDotsPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _FloatingOrb extends HookWidget {
  final double size;
  final double? top;
  final double? bottom;
  final double? left;
  final double? right;
  final Color color;
  final Duration duration;
  final bool reverse;

  const _FloatingOrb({
    required this.size,
    required this.color,
    required this.duration,
    this.top,
    this.bottom,
    this.left,
    this.right,
    this.reverse = false,
  });

  @override
  Widget build(BuildContext context) {
    final controller = useAnimationController(duration: duration);

    final offset = useAnimation(
      Tween<double>(
        begin: reverse ? 12 : -12,
        end: reverse ? -12 : 12,
      ).animate(CurvedAnimation(parent: controller, curve: Curves.easeInOut)),
    );

    useEffect(() {
      controller.repeat(reverse: true);
      return null;
    }, const []);

    return Positioned(
      top: top != null ? top! + offset : null,
      bottom: bottom != null ? bottom! - offset : null,
      left: left,
      right: right,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }
}

class _SplashWavePainter extends CustomPainter {
  const _SplashWavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.primary);

    final wave1 = Path()
      ..moveTo(0, size.height * 0.62)
      ..cubicTo(
        size.width * 0.22,
        size.height * 0.5,
        size.width * 0.58,
        size.height * 0.74,
        size.width,
        size.height * 0.55,
      )
      ..lineTo(size.width, 0)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(wave1, Paint()..color = AppColors.white10);

    final wave2 = Path()
      ..moveTo(0, size.height * 0.78)
      ..cubicTo(
        size.width * 0.35,
        size.height * 0.66,
        size.width * 0.72,
        size.height * 0.88,
        size.width,
        size.height * 0.7,
      )
      ..lineTo(size.width, 0)
      ..lineTo(0, 0)
      ..close();
    canvas.drawPath(wave2, Paint()..color = AppColors.black20);

    final bottomGlow = Path()
      ..moveTo(0, size.height * 0.88)
      ..cubicTo(
        size.width * 0.3,
        size.height * 0.8,
        size.width * 0.65,
        size.height,
        size.width,
        size.height * 0.86,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      bottomGlow,
      Paint()..color = AppColors.primary700.withValues(alpha: 0.6),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
