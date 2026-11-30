import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/city.dart';
import '../models/forecast.dart';

class OpenMeteoException implements Exception {
  final String message;
  OpenMeteoException(this.message);

  @override
  String toString() => message;
}

class OpenMeteoService {
  static const _timeout = Duration(seconds: 15);
  final http.Client _client;

  OpenMeteoService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<City>> searchCities(String name) async {
    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': name,
      'count': '10',
      'language': 'pt',
      'format': 'json',
    });

    final data = await _getJson(uri);
    final results = data['results'] as List<dynamic>?;
    if (results == null) return [];
    return results
        .map((e) => City.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Forecast> getForecast(double latitude, double longitude) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'current':
          'temperature_2m,relative_humidity_2m,precipitation,rain,wind_speed_10m',
      'hourly': 'temperature_2m,precipitation_probability,precipitation,rain',
      'daily':
          'temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max',
      'timezone': 'auto',
    });

    final data = await _getJson(uri);
    return Forecast.fromJson(data);
  }

  Future<Map<String, dynamic>> _getJson(Uri uri) async {
    try {
      final res = await _client.get(uri).timeout(_timeout);
      if (res.statusCode != 200) {
        throw OpenMeteoException(
            'Erro na API (HTTP ${res.statusCode}). Tente novamente.');
      }
      return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    } on OpenMeteoException {
      rethrow;
    } on TimeoutException {
      throw OpenMeteoException('A requisição demorou demais. Tente novamente.');
    } catch (_) {
      throw OpenMeteoException('Falha de conexão. Verifique sua internet.');
    }
  }
}
