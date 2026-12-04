import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../utils/result.dart';
import '../models/station.dart';

class VlilleApiService {
  VlilleApiService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static final _uri = Uri.https(
    'data.lillemetropole.fr',
    '/geoserver/ogc/features/v1/collections/dsp_ilevia:vlille_temps_reel/items',
    {'f': 'application/geo+json', 'limit': '1000'},
  );

  Future<Result<List<Station>>> fetchStations() async {
    try {
      final response = await _client.get(_uri).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        return Result.error(HttpException('HTTP ${response.statusCode}'));
      }

      final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final features = json['features'] as List<dynamic>;
      final stations = features
          .map((f) => Station.fromJson(
              (f as Map<String, dynamic>)['properties'] as Map<String, dynamic>))
          .toList();

      return Result.ok(stations);
    } on TimeoutException {
      return Result.error(HttpException('Timeout : API V\'Lille injoignable'));
    } on Exception catch (e) {
      return Result.error(e);
    }
  }
}

class HttpException implements Exception {
  HttpException(this.message);
  final String message;

  @override
  String toString() => message;
}