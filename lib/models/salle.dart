class Salle {
  final String id;
  final String nom;
  final String description;
  final String couleur;
  final String image;
  final bool actif;
  final int capacite;
  final Map<String, dynamic> raw;

  Salle({
    this.id = '',
    this.nom = '',
    this.description = '',
    this.couleur = '',
    this.image = '',
    this.actif = true,
    this.capacite = 0,
    this.raw = const {},
  });

  factory Salle.fromJson(Map<String, dynamic> json) {
    return Salle(
      id: (json['id'] ?? json['@id'] ?? '').toString(),
      nom: (json['nom'] ?? json['name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      couleur: (json['couleur'] ?? json['color'] ?? '').toString(),
      image: (json['image'] ?? json['backgroundImage'] ?? '').toString(),
      actif: json['actif'] ?? json['isActive'] ?? true,
      capacite: json['capacite'] ?? json['capacity'] ?? 0,
      raw: json,
    );
  }

  Map<String, dynamic> toJson() => {
    'nom': nom,
    'description': description,
    'couleur': couleur,
    'actif': actif,
  };
}

class TableRestaurant {
  final String id;
  final String numero;
  final String salleId;
  final String forme;
  final int places;
  final double x;
  final double y;
  final double width;
  final double height;
  final double rotation;
  final String statut;
  final bool pmr;
  final String qrCode;
  final Map<String, dynamic> raw;

  TableRestaurant({
    this.id = '',
    this.numero = '',
    this.salleId = '',
    this.forme = 'rectangle',
    this.places = 4,
    this.x = 0,
    this.y = 0,
    this.width = 100,
    this.height = 60,
    this.rotation = 0,
    this.statut = 'libre',
    this.pmr = false,
    this.qrCode = '',
    this.raw = const {},
  });

  factory TableRestaurant.fromJson(Map<String, dynamic> json) {
    return TableRestaurant(
      id: (json['id'] ?? json['@id'] ?? '').toString(),
      numero: (json['numero'] ?? json['number'] ?? json['nom'] ?? '').toString(),
      salleId: (json['salleId'] ?? json['salle'] ?? '').toString(),
      forme: (json['forme'] ?? json['shape'] ?? 'rectangle').toString(),
      places: json['places'] ?? json['seats'] ?? json['capacity'] ?? 4,
      x: _toDouble(json['x'] ?? json['posX'] ?? 0),
      y: _toDouble(json['y'] ?? json['posY'] ?? 0),
      width: _toDouble(json['width'] ?? json['largeur'] ?? 100),
      height: _toDouble(json['height'] ?? json['hauteur'] ?? 60),
      rotation: _toDouble(json['rotation'] ?? 0),
      statut: (json['statut'] ?? json['status'] ?? 'libre').toString(),
      pmr: json['pmr'] ?? json['accessiblePMR'] ?? false,
      qrCode: (json['qrCode'] ?? '').toString(),
      raw: json,
    );
  }

  Map<String, dynamic> toJson() => {
    'numero': numero,
    if (salleId.isNotEmpty) 'salleId': salleId,
    'forme': forme,
    'places': places,
    'x': x,
    'y': y,
    'width': width,
    'height': height,
    'rotation': rotation,
    'pmr': pmr,
  };

  static double _toDouble(dynamic v) => v is double ? v : (v is int ? v.toDouble() : double.tryParse(v?.toString() ?? '') ?? 0);
}

class DecorationSalle {
  final String id;
  final String type;
  final String salleId;
  final double x;
  final double y;
  final double width;
  final double height;
  final double rotation;
  final String couleur;
  final Map<String, dynamic> raw;

  DecorationSalle({
    this.id = '',
    this.type = '',
    this.salleId = '',
    this.x = 0,
    this.y = 0,
    this.width = 50,
    this.height = 50,
    this.rotation = 0,
    this.couleur = '',
    this.raw = const {},
  });

  factory DecorationSalle.fromJson(Map<String, dynamic> json) {
    return DecorationSalle(
      id: (json['id'] ?? json['@id'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      salleId: (json['salleId'] ?? json['salle'] ?? '').toString(),
      x: _toDouble(json['x'] ?? json['posX'] ?? 0),
      y: _toDouble(json['y'] ?? json['posY'] ?? 0),
      width: _toDouble(json['width'] ?? json['largeur'] ?? 50),
      height: _toDouble(json['height'] ?? json['hauteur'] ?? 50),
      rotation: _toDouble(json['rotation'] ?? 0),
      couleur: (json['couleur'] ?? json['color'] ?? '').toString(),
      raw: json,
    );
  }

  Map<String, dynamic> toJson() => {
    'type': type,
    if (salleId.isNotEmpty) 'salleId': salleId,
    'x': x,
    'y': y,
    'width': width,
    'height': height,
    'rotation': rotation,
    'couleur': couleur,
  };

  static double _toDouble(dynamic v) => v is double ? v : (v is int ? v.toDouble() : double.tryParse(v?.toString() ?? '') ?? 0);
}

class ChartePlanTable {
  final String id;
  final String nom;
  final Map<String, String> couleurs;
  final Map<String, dynamic> raw;

  ChartePlanTable({
    this.id = '',
    this.nom = '',
    this.couleurs = const {},
    this.raw = const {},
  });

  factory ChartePlanTable.fromJson(Map<String, dynamic> json) {
    return ChartePlanTable(
      id: (json['id'] ?? json['@id'] ?? '').toString(),
      nom: (json['nom'] ?? json['name'] ?? '').toString(),
      couleurs: (json['couleurs'] as Map?)?.map((k, v) => MapEntry(k.toString(), v.toString())) ?? {},
      raw: json,
    );
  }
}
