import 'package:flutter/material.dart';
import '../errors/failure.dart';
import 'empty_state.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.failure, this.onRetry});

  final Failure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final icon = switch (failure) {
      NetworkFailure() => Icons.wifi_off_rounded,
      UnauthorizedFailure() => Icons.lock_outline_rounded,
      ValidationFailure() => Icons.error_outline_rounded,
      _ => Icons.cloud_off_rounded,
    };

    return EmptyState(
      icon: icon,
      title: 'Oups, une erreur est survenue',
      message: failure.message,
      actionLabel: onRetry != null ? 'Réessayer' : null,
      onAction: onRetry,
    );
  }
}
