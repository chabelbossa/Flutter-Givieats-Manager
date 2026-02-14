class Client {
  final String id;
  final String prenom;
  final String nom;
  final String email;
  final String telephone;
  final List<String> tags;
  final double depense;
  final int visites;
  final double panierMoyen;
  final int noShow;
  final String clientDepuis;
  final String lastOnline;
  final List<String> dietTags;
  final String notes;
  final List<ClientFavori> favoris;
  final List<ClientHistorique> historique;
  final Map<String, dynamic> raw;

  Client({
    this.id = '',
    this.prenom = '',
    this.nom = '',
    this.email = '',
    this.telephone = '',
    this.tags = const [],
    this.depense = 0,
    this.visites = 0,
    this.panierMoyen = 0,
    this.noShow = 0,
    this.clientDepuis = '',
    this.lastOnline = '',
    this.dietTags = const [],
    this.notes = '',
    this.favoris = const [],
    this.historique = const [],
    this.raw = const {},
  });

  String get fullName => '$prenom $nom'.trim();

  String get initials {
    final p = prenom.isNotEmpty ? prenom[0].toUpperCase() : '';
    final n = nom.isNotEmpty ? nom[0].toUpperCase() : '';
    return '$p$n';
  }

  factory Client.fromJson(Map<String, dynamic> json) {
    return Client(
      id: (json['id'] ?? json['@id'] ?? '').toString(),
      prenom: (json['prenom'] ?? json['firstName'] ?? '').toString(),
      nom: (json['nom'] ?? json['name'] ?? json['lastName'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      telephone: (json['telephone'] ?? json['phone'] ?? '').toString(),
      tags: (json['tags'] as List?)?.map((e) => e.toString()).toList() ?? [],
      depense: _toDouble(json['depense'] ?? json['totalDepenses'] ?? json['totalSpent'] ?? 0),
      visites: _toInt(json['visites'] ?? json['nbCommandes'] ?? json['ordersCount'] ?? 0),
      panierMoyen: _toDouble(json['panierMoyen'] ?? 0),
      noShow: _toInt(json['noShow'] ?? 0),
      clientDepuis: (json['clientDepuis'] ?? json['createdAt'] ?? '').toString(),
      lastOnline: (json['lastOnline'] ?? json['dernierConnexion'] ?? '').toString(),
      dietTags: (json['dietTags'] as List?)?.map((e) => e.toString()).toList() ?? [],
      notes: (json['notes'] ?? '').toString(),
      favoris: (json['favoris'] as List?)?.map((e) => ClientFavori.fromJson(e)).toList() ?? [],
      historique: (json['historique'] as List?)?.map((e) => ClientHistorique.fromJson(e)).toList() ?? [],
      raw: json,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'prenom': prenom,
    'nom': nom,
    'email': email,
    'telephone': telephone,
    'tags': tags,
    'notes': notes,
  };

  static int _toInt(dynamic v) => v is int ? v : (v is double ? v.toInt() : int.tryParse(v?.toString() ?? '') ?? 0);
  static double _toDouble(dynamic v) => v is double ? v : (v is int ? v.toDouble() : double.tryParse(v?.toString() ?? '') ?? 0);
}

class ClientFavori {
  final String nom;
  final int commandes;

  const ClientFavori({this.nom = '', this.commandes = 0});

  factory ClientFavori.fromJson(Map<String, dynamic> json) {
    return ClientFavori(
      nom: (json['nom'] ?? '').toString(),
      commandes: json['commandes'] ?? 0,
    );
  }
}

class ClientHistorique {
  final String id;
  final String type;
  final String date;
  final String statut;
  final String montant;

  const ClientHistorique({
    this.id = '',
    this.type = '',
    this.date = '',
    this.statut = '',
    this.montant = '',
  });

  factory ClientHistorique.fromJson(Map<String, dynamic> json) {
    return ClientHistorique(
      id: (json['id'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      date: (json['date'] ?? '').toString(),
      statut: (json['statut'] ?? '').toString(),
      montant: (json['montant'] ?? '').toString(),
    );
  }
}
