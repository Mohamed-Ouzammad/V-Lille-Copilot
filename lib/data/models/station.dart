class Station {
  final int id;
  final String name;
  final String address;
  final String city;
  final int bikes;
  final int docks;
  final String state;
  final bool connected;
  final double lat;
  final double lon;
  final DateTime? updatedAt;

  const Station({
    required this.id,
    required this.name,
    required this.address,
    required this.city,
    required this.bikes,
    required this.docks,
    required this.state,
    required this.connected,
    required this.lat,
    required this.lon,
    required this.updatedAt,
  });

  bool get inService => state == 'EN SERVICE' && connected;

  factory Station.fromJson(Map<String, dynamic> p) {
    return Station(
      id: (p['identifiant_station'] as num).toInt(),
      name: p['nom'] as String? ?? '',
      address: p['adresse'] as String? ?? '',
      city: p['commune'] as String? ?? '',
      bikes: (p['nb_velos_dispo'] as num?)?.toInt() ?? 0,
      docks: (p['nb_places_dispo'] as num?)?.toInt() ?? 0,
      state: p['etat'] as String? ?? '',
      connected: p['etat_connexion'] == 'CONNECTÉ',
      lat: (p['y'] as num).toDouble(),
      lon: (p['x'] as num).toDouble(),
      updatedAt: DateTime.tryParse(p['date_modification']?.toString() ?? ''),
    );
  }

  Map<String, Object?> toDbMap() => {
      'station_id': id,
      'name': name,
      'address': address,
      'city': city,
      'bikes': bikes,
      'docks': docks,
      'state': state,
      'connected': connected ? 1 : 0,
      'lat': lat,
      'lon': lon,
      'updated_at': updatedAt?.toIso8601String(),
    };

factory Station.fromDbMap(Map<String, Object?> m) => Station(
      id: m['station_id'] as int,
      name: m['name'] as String,
      address: m['address'] as String? ?? '',
      city: m['city'] as String? ?? '',
      bikes: m['bikes'] as int,
      docks: m['docks'] as int,
      state: m['state'] as String? ?? '',
      connected: m['connected'] == 1,
      lat: m['lat'] as double,
      lon: m['lon'] as double,
      updatedAt: DateTime.tryParse(m['updated_at'] as String? ?? ''),
    );
}