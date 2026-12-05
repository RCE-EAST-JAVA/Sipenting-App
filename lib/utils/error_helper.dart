import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../theme/colors.dart';
import '../theme/typography.dart';

class ErrorHelper {
  ErrorHelper._();

  /// Ubah error teknis menjadi pesan singkat yang ramah pengguna.
  static String format(
    Object error, {
    String? prefix,
    String fallback = 'Terjadi kesalahan. Silakan coba lagi.',
  }) {
    debugPrint('App error: $error');

    String message;
    final raw = error.toString();
    final lower = raw.toLowerCase();

    if (error is TimeoutException) {
      message = 'Koneksi lambat atau waktu permintaan habis. Silakan coba lagi.';
    } else if (error is HandshakeException ||
        error is TlsException ||
        error is CertificateException ||
        lower.contains('certificate_verify_failed') ||
        lower.contains('handshakeexception') ||
        lower.contains('tlsexception')) {
      message =
          'Koneksi aman (SSL) ke server bermasalah. Periksa tanggal perangkat atau coba lagi nanti.';
    } else if (error is SocketException ||
        error is HttpException ||
        (error is http.ClientException && _isNetworkText(lower)) ||
        _isNetworkText(lower)) {
      message = 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.';
    } else if (error is http.ClientException) {
      message = 'Gagal menghubungi server. Silakan coba lagi.';
    } else if (error is FormatException) {
      message = 'Respons server tidak valid. Silakan coba lagi nanti.';
    } else {
      final cleaned = raw
          .replaceFirst(RegExp(r'^Exception:\s*'), '')
          .replaceFirst(RegExp(r'^Error:\s*'), '')
          .trim();

      message = (cleaned.isEmpty || _looksTechnical(cleaned.toLowerCase()))
          ? fallback
          : cleaned;
    }

    if (prefix != null &&
        prefix.isNotEmpty &&
        !message.toLowerCase().startsWith(prefix.toLowerCase())) {
      return '$prefix: $message';
    }
    return message;
  }

  static bool _isNetworkText(String lower) {
    return lower.contains('socketexception') ||
        lower.contains('failed host lookup') ||
        lower.contains('network is unreachable') ||
        lower.contains('connection refused') ||
        lower.contains('connection reset') ||
        lower.contains('connection closed') ||
        lower.contains('software caused connection abort');
  }

  static bool _looksTechnical(String lower) {
    return lower.contains('os error') ||
        lower.contains('errno') ||
        lower.contains('handshake.cc') ||
        lower.contains('dart:') ||
        lower.contains('package:') ||
        lower.contains('stacktrace');
  }

  /// Tampilkan SnackBar error yang rapi dan seragam.
  static void showSnackBar(
    BuildContext context,
    Object error, {
    String? prefix,
    String fallback = 'Terjadi kesalahan. Silakan coba lagi.',
    Duration duration = const Duration(seconds: 4),
  }) {
    final message = format(error, prefix: prefix, fallback: fallback);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: AppTypography.bodyMedium.copyWith(color: Colors.white),
          ),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          duration: duration,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
        ),
      );
  }
}
