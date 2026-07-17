import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:pin_code_fields/pin_code_fields.dart';

import '../../../../core/config/app_constants.dart';
import '../../../../core/router/route_paths.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_button.dart';
import '../../application/auth_controller.dart';

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  final _codeController = TextEditingController();
  Timer? _cooldownTimer;
  int _secondsLeft = AppConstants.otpResendCooldown.inSeconds;

  @override
  void initState() {
    super.initState();
    _startCooldown();
  }

  void _startCooldown() {
    _secondsLeft = AppConstants.otpResendCooldown.inSeconds;
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsLeft <= 1) {
        timer.cancel();
        setState(() => _secondsLeft = 0);
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final ok = await ref.read(authControllerProvider.notifier).verifyOtp(_codeController.text);
    if (ok && mounted) context.go(RoutePaths.home);
  }

  Future<void> _resend() async {
    final phone = ref.read(authControllerProvider).otpPhone;
    if (phone == null) return;
    await ref.read(authControllerProvider.notifier).requestOtp(phone);
    if (mounted) _startCooldown();
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final scheme = Theme.of(context).colorScheme;
    final phone = authState.otpPhone;

    ref.listen(authControllerProvider, (previous, next) {
      if (next.errorMessage != null && next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(next.errorMessage!)));
      }
    });

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Entrez le code reçu', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: AppSpacing.sm),
              Text(
                phone != null
                    ? 'Un code à 4 chiffres a été envoyé au ${AppFormatters.phoneReadable(phone)}.'
                    : 'Un code à 4 chiffres vous a été envoyé par SMS.',
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: scheme.onSurface.withValues(alpha: 0.65)),
              ),
              const SizedBox(height: AppSpacing.xxl),
              PinCodeTextField(
                appContext: context,
                length: 4,
                controller: _codeController,
                keyboardType: TextInputType.number,
                animationType: AnimationType.fade,
                pinTheme: PinTheme(
                  shape: PinCodeFieldShape.box,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  fieldHeight: 56,
                  fieldWidth: 56,
                  activeColor: scheme.primary,
                  selectedColor: scheme.primary,
                  inactiveColor: scheme.outline,
                  activeFillColor: scheme.surface,
                  selectedFillColor: scheme.surface,
                  inactiveFillColor: scheme.surface,
                ),
                enableActiveFill: true,
                onCompleted: (_) => _verify(),
                onChanged: (_) {},
              ),
              const SizedBox(height: AppSpacing.xxl),
              AppButton(label: 'Vérifier', loading: authState.isLoading, onPressed: _verify),
              const SizedBox(height: AppSpacing.lg),
              Center(
                child: _secondsLeft > 0
                    ? Text(
                        'Renvoyer le code dans ${_secondsLeft}s',
                        style: Theme.of(
                          context,
                        ).textTheme.bodyMedium?.copyWith(color: scheme.onSurface.withValues(alpha: 0.55)),
                      )
                    : TextButton(onPressed: _resend, child: const Text('Renvoyer le code')),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
