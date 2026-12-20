import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wallet_unsaac/core/config/api_config.dart';
import 'package:wallet_unsaac/features/weather/data/open_meteo_mapper.dart';
import 'package:wallet_unsaac/features/weather/domain/entities/weather.dart';
import 'package:wallet_unsaac/features/weather/domain/failures/weather_failure.dart';
import 'package:wallet_unsaac/features/weather/domain/repositories/weather_repository.dart';

/// Implementación HTTP de [WeatherRepository] contra la API pública Open-Meteo.
///
/// Incluye construcción segura de [Uri], timeout acotado, política de reintento
/// automático (1 reintento solo en fallos transitorios), cabecera opcional
/// `Authorization: Bearer` vía `--dart-define` (Reto 3) y caché local (Reto 2).
class OpenMeteoWeatherRepository implements WeatherRepository {
  OpenMeteoWeatherRepository({
    http.Client? client,
    String? baseUrl,
    String? apiKey,
    this.timeout = ApiConfig.requestTimeout,
    this.maxRetries = ApiConfig.maxAutoRetries,
    this.preferences,
  })  : _client = client ?? http.Client(),
        _baseUrl = baseUrl ?? ApiConfig.weatherBaseUrl,
        _apiKey = apiKey ?? ApiConfig.weatherApiKey;

  final http.Client _client;
  final String _baseUrl;
  final String _apiKey;
  final Duration timeout;
  final int maxRetries;
  final SharedPreferences? preferences;

  Weather? _inMemoryCache;

  static const String _cacheKey = 'wallet_unsaac_cached_weather_v1';

  Uri buildUri({required double latitude, required double longitude}) {
    final parsed = Uri.parse(_baseUrl);
    return parsed.replace(
      path: '/v1/forecast',
      queryParameters: {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'current': 'temperature_2m,wind_speed_10m,weather_code',
        'timezone': 'auto',
      },
    );
  }

  Map<String, String> _buildHeaders() {
    return {
      'Accept': 'application/json',
      if (_apiKey.trim().isNotEmpty) 'Authorization': 'Bearer ${_apiKey.trim()}',
    };
  }

  @override
  Future<Weather> fetchCurrentWeather({
    double? latitude,
    double? longitude,
    String? city,
  }) async {
    final lat = latitude ?? ApiConfig.cuscoLatitude;
    final lon = longitude ?? ApiConfig.cuscoLongitude;
    final cityName = city ?? ApiConfig.cuscoCityName;
    final uri = buildUri(latitude: lat, longitude: lon);
    final headers = _buildHeaders();

    WeatherException? lastError;

    for (var attempt = 0; attempt <= maxRetries; attempt++) {
      try {
        final response =
            await _client.get(uri, headers: headers).timeout(timeout);
        final weather = _handleResponse(response, city: cityName);
        await _saveCache(weather);
        return weather;
      } on WeatherException catch (e) {
        lastError = e;
        if (!e.isTransient || attempt == maxRetries) {
          rethrow;
        }
      } on TimeoutException {
        lastError = const WeatherException(
          reason: WeatherFailureReason.timeout,
          message: WeatherMessages.timeout,
        );
        if (attempt == maxRetries) {
          throw lastError;
        }
      } on SocketException {
        lastError = const WeatherException(
          reason: WeatherFailureReason.noConnection,
          message: WeatherMessages.noConnection,
        );
        if (attempt == maxRetries) {
          throw lastError;
        }
      } on http.ClientException {
        lastError = const WeatherException(
          reason: WeatherFailureReason.noConnection,
          message: WeatherMessages.noConnection,
        );
        if (attempt == maxRetries) {
          throw lastError;
        }
      } on FormatException {
        throw const WeatherException(
          reason: WeatherFailureReason.invalidFormat,
          message: WeatherMessages.invalidFormat,
        );
      } catch (_) {
        throw const WeatherException(
          reason: WeatherFailureReason.unknown,
          message: WeatherMessages.unknown,
        );
      }
    }

    throw lastError ??
        const WeatherException(
          reason: WeatherFailureReason.unknown,
          message: WeatherMessages.unknown,
        );
  }

  Weather _handleResponse(http.Response response, {required String city}) {
    final code = response.statusCode;

    if (code >= 200 && code < 300) {
      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const WeatherException(
          reason: WeatherFailureReason.invalidFormat,
          message: WeatherMessages.invalidFormat,
          statusCode: 200,
        );
      }
      return OpenMeteoMapper.fromJson(decoded, city: city);
    }

    if (code == 401) {
      throw const WeatherException(
        reason: WeatherFailureReason.unauthorized,
        message: WeatherMessages.unauthorized,
        statusCode: 401,
      );
    }
    if (code == 403) {
      throw const WeatherException(
        reason: WeatherFailureReason.forbidden,
        message: WeatherMessages.forbidden,
        statusCode: 403,
      );
    }
    if (code == 404) {
      throw const WeatherException(
        reason: WeatherFailureReason.notFound,
        message: WeatherMessages.notFound,
        statusCode: 404,
      );
    }
    if (code >= 500 && code < 600) {
      throw WeatherException(
        reason: WeatherFailureReason.serverError,
        message: WeatherMessages.serverError,
        statusCode: code,
      );
    }

    throw WeatherException(
      reason: WeatherFailureReason.unknown,
      message: '${WeatherMessages.unknown} (HTTP $code)',
      statusCode: code,
    );
  }

  Future<void> _saveCache(Weather weather) async {
    _inMemoryCache = weather.copyWith(isFromCache: true);
    if (preferences != null) {
      await preferences!.setString(_cacheKey, jsonEncode(weather.toCacheMap()));
    }
  }

  @override
  Future<Weather?> loadCachedWeather() async {
    if (_inMemoryCache != null) return _inMemoryCache;
    if (preferences == null) return null;
    final raw = preferences!.getString(_cacheKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      _inMemoryCache = Weather.fromCacheMap(decoded);
      return _inMemoryCache;
    } catch (_) {
      return null;
    }
  }
}
