import 'package:material_ui/material_ui.dart';

import 'data/models/station.dart';
import 'data/services/database_service.dart';
import 'data/services/vlille_api_service.dart';
import 'utils/result.dart';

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
    final api = VlilleApiService();
    final db = DatabaseService();

    final before = await db.getStationsCache();
    final result = await api.fetchStations();

    switch (result) {
      case Ok(:final value):
        await db.replaceStationsCache(value.map((s) => s.toDbMap()).toList());
        final after = await db.getStationsCache();
        final first = Station.fromDbMap(after.first);
        setState(() => _result =
            'Cache SQLite avant appel : ${before.length} stations\n'
            'API : ${value.length} stations reçues\n'
            'Cache SQLite après appel : ${after.length} stations\n\n'
            'Relue depuis SQLite : ${first.name}, ${first.bikes} vélos');
      case Error(:final error):
        setState(() => _result =
            'API en erreur : $error\n'
            'Cache disponible : ${before.length} stations');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Test API V'Lille + SQLite")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: SelectableText(_result),
      ),
    );
  }
}