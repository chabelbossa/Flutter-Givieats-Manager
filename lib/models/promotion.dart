class Promotion {
  final String id;
  final String apiId;
  final String nom;
  final String description;
  final String type;
  final double reduction;
  final String reductionType;
  final bool actif;
  final String dateDebut;
  final String dateFin;
  final String couleur;
  final List<String> categories;
  final List<String> cibles;
  final String conditions;
  final int minCommande;
  final int maxUtilisations;
  final Map<String, dynamic> raw;

  Promotion({
    this.id = '',
    this.apiId = '',
    this.nom = '',
    this.description = '',
    this.type = '',
    this.reduction = 0,
    this.reductionType = 'pourcentage',
    this.actif = true,
    this.dateDebut = '',
    this.dateFin = '',
    this.couleur = '',
    this.categories = const [],
    this.cibles = const [],
    this.conditions = '',
    this.minCommande = 0,
    this.maxUtilisations = 0,
    this.raw = const {},
  });

  factory Promotion.fromJson(Map<String, dynamic> json) {
    final r = json['reduction'] ?? json['discount'] ?? 0;
    return Promotion(
      id: (json['id'] ?? json['@id'] ?? '').toString(),
      apiId: (json['apiId'] ?? '').toString(),
      nom: (json['nom'] ?? json['name'] ?? json['titre'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      reduction: r is double ? r : (r is int ? r.toDouble() : double.tryParse(r.toString()) ?? 0),
      reductionType: (json['reductionType'] ?? json['typeReduction'] ?? 'pourcentage').toString(),
      actif: json['actif'] ?? json['isActive'] ?? true,
      dateDebut: (json['dateDebut'] ?? json['startDate'] ?? '').toString(),
      dateFin: (json['dateFin'] ?? json['endDate'] ?? '').toString(),
      couleur: (json['couleur'] ?? json['color'] ?? '').toString(),
      categories: (json['categories'] as List?)?.map((e) => e.toString()).toList() ?? [],
      cibles: (json['cibles'] as List?)?.map((e) => e.toString()).toList() ?? [],
      conditions: (json['conditions'] ?? '').toString(),
      minCommande: json['minCommande'] ?? 0,
      maxUtilisations: json['maxUtilisations'] ?? 0,
      raw: json,
    );
  }

  Map<String, dynamic> toJson() => {
    'nom': nom,
    'description': description,
    'type': type,
    'reduction': reduction,
    'reductionType': reductionType,
    'actif': actif,
    'dateDebut': dateDebut,
    'dateFin': dateFin,
    'couleur': couleur,
    'categories': categories,
    'cibles': cibles,
    'conditions': conditions,
    'minCommande': minCommande,
    'maxUtilisations': maxUtilisations,
  };
}

class FidelityProgram {
  final bool actif;
  final String dateAdhesion;
  final int points;
  final int palier;
  final double recompense;
  final Map<String, dynamic> raw;

  FidelityProgram({
    this.actif = false,
    this.dateAdhesion = '',
    this.points = 0,
    this.palier = 0,
    this.recompense = 0,
    this.raw = const {},
  });

  factory FidelityProgram.fromJson(Map<String, dynamic> json) {
    return FidelityProgram(
      actif: json['actif'] == true || json['adherent'] == true,
      dateAdhesion: (json['dateAdhesion'] ?? json['date_adhesion'] ?? '').toString(),
      points: json['points'] ?? 0,
      palier: json['palier'] ?? 0,
      recompense: (json['recompense'] ?? 0).toDouble(),
      raw: json,
    );
  }
}
