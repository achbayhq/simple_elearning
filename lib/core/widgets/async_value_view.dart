import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../error/error_mapper.dart';
import '../error/failure.dart';
import 'error_view.dart';
import 'loading_view.dart';

/// Menangani loading, error, dan data untuk [AsyncValue] di satu tempat.
///
/// - Loading awal atau retry setelah error: tampilkan loading.
/// - Refresh saat data sudah ada: data lama tetap tampil.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({
    super.key,
    required this.value,
    required this.data,
    required this.onRetry,
    this.loadingMessage,
  });

  final AsyncValue<T> value;
  final Widget Function(T data) data;
  final VoidCallback onRetry;
  final String? loadingMessage;

  @override
  Widget build(BuildContext context) {
    if (value.isLoading && !value.hasValue) {
      return LoadingView(message: loadingMessage);
    }

    if (value.hasError && !value.isLoading) {
      final error = value.error!;
      return ErrorView(
        message: errorMessage(error),
        icon: error is NetworkFailure ? Icons.wifi_off : Icons.error_outline,
        onRetry: onRetry,
      );
    }

    return data(value.requireValue);
  }
}