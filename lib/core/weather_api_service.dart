import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'advance_dart.dart';

/// Weather model parsed from the open-source Open-Meteo REST API.
@immutable
class CafeWeather {
  const CafeWeather({
    required this.temperatureC,
    required this.weatherCode,
    required this.description,
    required this.drinkSuggestion,
    required this.fetchedAt,
  });

  final double temperatureC;
  final int weatherCode;
  final String description;
  final String drinkSuggestion;
  final DateTime fetchedAt;
}

/// Consumes the free, open-source Open-Meteo API for Kampus Teknik Unhas Gowa
/// (`-5.2308, 119.5023`) to display live weather & drink recommendations.
class WeatherApiService {
  WeatherApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static final Uri _endpoint = Uri.parse(
    'https://api.open-meteo.com/v1/forecast'
    '?latitude=-5.2308'
    '&longitude=119.5023'
    '&current=temperature_2m,weather_code'
    '&timezone=Asia%2FMakassar',
  );

  Future<AppResult<CafeWeather>> fetchKampusWeather() async {
    try {
      final response = await _client
          .get(_endpoint, headers: const {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 6));

      if (response.statusCode != 200) {
        return AppFailure<CafeWeather>(
          'Open-Meteo returned HTTP ${response.statusCode}',
        );
      }

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final current = decoded['current'] as Map<String, dynamic>? ?? const {};
      final temp = (current['temperature_2m'] as num?)?.toDouble() ?? 29.0;
      final code = (current['weather_code'] as num?)?.toInt() ?? 0;

      return AppSuccess<CafeWeather>(
        CafeWeather(
          temperatureC: temp,
          weatherCode: code,
          description: _describeWmoCode(code),
          drinkSuggestion: _suggestDrink(temp: temp, weatherCode: code),
          fetchedAt: DateTime.now(),
        ),
      );
    } catch (error) {
      return AppFailure<CafeWeather>(
        'Tidak dapat memuat cuaca Open-Meteo',
        error,
      );
    }
  }

  static String _describeWmoCode(int code) {
    return switch (code) {
      0 => 'Cerah',
      1 || 2 || 3 => 'Berawan',
      45 || 48 => 'Berkabut',
      51 || 53 || 55 || 61 || 63 || 65 => 'Hujan',
      80 || 81 || 82 => 'Hujan Ringan',
      95 || 96 || 99 => 'Badai Petir',
      _ => 'Cerah Berawan',
    };
  }

  static String _suggestDrink({
    required double temp,
    required int weatherCode,
  }) {
    if (weatherCode >= 51 || temp < 26.0) {
      return 'Cocok untuk Hot Cafe Latte atau Espresso hangat';
    }
    if (temp >= 30.0) {
      return 'Cuaca hangat — segarkan dengan Iced Matcha Latte';
    }
    return 'Pas untuk Cafe Latte & French Fries';
  }
}
