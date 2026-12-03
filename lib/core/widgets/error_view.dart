import 'package:flutter/material.dart';

import '../api/api_exception.dart';

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final (icon, message, canRetry) = switch (error) {
      NoConnectionException() => (Icons.wifi_off, 'No connection', true),
      ServerException(:final status) => (
        Icons.cloud_off,
        'Server error ($status). Try again later.',
        true,
      ),
      NotFoundException() => (Icons.search_off, 'Nothing was found', false),
      UnauthorizedException() => (
        Icons.lock_outline,
        'Please sign in again',
        false,
      ),
      RequestRejectedException(:final status) => (
        Icons.block,
        'The server rejected the request ($status)',
        false,
      ),
      BadResponseException() => (
        Icons.error_outline,
        'Something went wrong. We are looking into it.',
        false,
      ),
    };

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 48),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          if (canRetry)
            ElevatedButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}
