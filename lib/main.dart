import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'data/models/station.dart';

void main() => runApp(const MaterialApp(home: ApiTestScreen()));

class ApiTestScreen extends StatefulWidget {
  const ApiTestScreen({super.key});

  @override
  State<ApiTestScreen> createState() => _ApiTestScreenState();
}

class _ApiTestScreenState extends State<ApiTestScreen> {
  String _result = 'Chargement…';

  @override
  void initState() {
    super.initState();
    _callApi();
  }

  Future<void> _callApi() async {
    try {
      final uri = Uri.https(
        'data.lillemetropole.fr',
        '/geoserver/ogc/features/v1/collections/dsp_ilevia:vlille_temps_reel/items',
        {'f': 'application/geo+json', 'limit': '1000'},
      );

      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        setState(() => _result = 'Erreur HTTP ${response.statusCode}');
        return;
      }

      final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      final features = json['features'] as List<dynamic>;
      final stations = features
          .map((f) => Station.fromJson(
              (f as Map<String, dynamic>)['properties'] as Map<String, dynamic>))
          .toList();

      final inService = stations.where((s) => s.inService).length;
      final sample = stations
          .take(5)
          .map((s) => '${s.name} : ${s.bikes} vélos, ${s.docks} places')
          .join('\n');

      setState(() => _result =
          '${stations.length} stations reçues (${json['numberMatched']} au total)\n'
          '$inService en service\n\n$sample');
    } catch (e) {
      setState(() => _result = 'Échec : $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Test API V'Lille")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: SelectableText(_result),
      ),
    );
  }
}