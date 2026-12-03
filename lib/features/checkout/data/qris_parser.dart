import 'package:flutter/foundation.dart';

/// Parsed result of a scanned QRIS payment payload.
@immutable
class QrisScanResult {
  const QrisScanResult({
    required this.rawPayload,
    required this.isEmvQris,
    this.merchantName,
    this.merchantCity,
    this.amount,
    this.isCrcValid,
  });

  final String rawPayload;
  final bool isEmvQris;
  final String? merchantName;
  final String? merchantCity;
  final int? amount;
  final bool? isCrcValid;

  /// Human-friendly label shown in the verified QRIS banner.
  String get displayLabel {
    final name = merchantName?.trim() ?? '';
    final city = merchantCity?.trim() ?? '';
    if (name.isNotEmpty && city.isNotEmpty) {
      return '$name • $city';
    }
    if (name.isNotEmpty) {
      return name;
    }
    return 'QRIS Terverifikasi';
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is QrisScanResult &&
          runtimeType == other.runtimeType &&
          rawPayload == other.rawPayload &&
          isEmvQris == other.isEmvQris &&
          merchantName == other.merchantName &&
          merchantCity == other.merchantCity &&
          amount == other.amount &&
          isCrcValid == other.isCrcValid;

  @override
  int get hashCode => Object.hash(
    rawPayload,
    isEmvQris,
    merchantName,
    merchantCity,
    amount,
    isCrcValid,
  );
}

/// Parses and validates EMVCo QRIS payloads and payment URIs scanned from camera.
abstract final class QrisParser {
  /// Computes CRC-16/CCITT-FALSE (`poly = 0x1021`, `init = 0xFFFF`) as 4 uppercase hex chars.
  static String computeCrc16Ccitt(String input) {
    var crc = 0xFFFF;
    for (final codeUnit in input.codeUnits) {
      crc ^= (codeUnit & 0xFF) << 8;
      for (var i = 0; i < 8; i++) {
        if ((crc & 0x8000) != 0) {
          crc = ((crc << 1) ^ 0x1021) & 0xFFFF;
        } else {
          crc = (crc << 1) & 0xFFFF;
        }
      }
    }
    return crc.toRadixString(16).toUpperCase().padLeft(4, '0');
  }

  /// Parses [raw] into a [QrisScanResult] or returns `null` if invalid.
  static QrisScanResult? parse(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return null;
    }

    if (trimmed.startsWith('000201')) {
      return _parseEmvQris(trimmed);
    }

    return _parsePaymentUri(trimmed);
  }

  static QrisScanResult? _parseEmvQris(String payload) {
    final tags = <String, String>{};
    var offset = 0;

    while (offset < payload.length) {
      if (offset + 4 > payload.length) {
        return null;
      }
      final tag = payload.substring(offset, offset + 2);
      final lengthStr = payload.substring(offset + 2, offset + 4);
      final length = int.tryParse(lengthStr);
      if (length == null ||
          length < 0 ||
          offset + 4 + length > payload.length) {
        return null;
      }
      final value = payload.substring(offset + 4, offset + 4 + length);
      tags[tag] = value;
      offset += 4 + length;
    }

    if (tags['00'] != '01') {
      return null;
    }

    final merchantName = tags['59']?.trim();
    final hasMerchantName = merchantName != null && merchantName.isNotEmpty;
    final hasCountryId = tags['58']?.trim().toUpperCase() == 'ID';
    final hasMerchantAccountTag = tags.keys.any((tag) {
      final numericTag = int.tryParse(tag);
      return numericTag != null && numericTag >= 26 && numericTag <= 51;
    });

    if (!hasMerchantName && !hasCountryId && !hasMerchantAccountTag) {
      return null;
    }

    final crcValue = tags['63'];
    bool? isCrcValid;
    if (crcValue != null) {
      if (crcValue.length != 4 || payload.length < 4) {
        return null;
      }
      final dataWithoutCrc = payload.substring(0, payload.length - 4);
      final expectedCrc = computeCrc16Ccitt(dataWithoutCrc);
      if (expectedCrc != crcValue.toUpperCase()) {
        return null;
      }
      isCrcValid = true;
    }

    final merchantCity = tags['60']?.trim();
    final rawAmount = tags['54']?.trim();
    final parsedAmount =
        rawAmount != null ? double.tryParse(rawAmount)?.round() : null;

    return QrisScanResult(
      rawPayload: payload,
      isEmvQris: true,
      merchantName: hasMerchantName ? merchantName : null,
      merchantCity: (merchantCity != null && merchantCity.isNotEmpty)
          ? merchantCity
          : null,
      amount: (parsedAmount != null && parsedAmount > 0) ? parsedAmount : null,
      isCrcValid: isCrcValid,
    );
  }

  static QrisScanResult? _parsePaymentUri(String raw) {
    final uri = Uri.tryParse(raw);
    if (uri == null) {
      return null;
    }

    final scheme = uri.scheme.toLowerCase();
    final host = uri.host.toLowerCase();
    final path = uri.path.toLowerCase();

    final isQrisScheme =
        scheme == 'qris' && (host.isNotEmpty || path.isNotEmpty);
    final isPaymentHttpOrAppUri =
        (scheme == 'https' || scheme == 'wecafe' || scheme == 'ozeis') &&
        host.isNotEmpty &&
        (host.contains('qris') ||
            host.contains('pay') ||
            path.contains('qris') ||
            path.contains('pay'));

    if (!isQrisScheme && !isPaymentHttpOrAppUri) {
      return null;
    }

    final queryMerchant = uri.queryParameters['merchant']?.trim();
    final merchantName = (queryMerchant != null && queryMerchant.isNotEmpty)
        ? queryMerchant
        : (uri.host.isNotEmpty ? uri.host : null);

    final rawAmount = uri.queryParameters['amount']?.trim();
    final parsedAmount =
        rawAmount != null ? double.tryParse(rawAmount)?.round() : null;

    return QrisScanResult(
      rawPayload: raw,
      isEmvQris: false,
      merchantName: merchantName,
      amount: (parsedAmount != null && parsedAmount > 0) ? parsedAmount : null,
    );
  }
}
