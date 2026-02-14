class Donation {
  final String id;
  final String donorName;
  final double montant;
  final String commandeId;
  final String date;
  final String restaurantId;
  final Map<String, dynamic> raw;

  Donation({
    this.id = '',
    this.donorName = '',
    this.montant = 0,
    this.commandeId = '',
    this.date = '',
    this.restaurantId = '',
    this.raw = const {},
  });

  factory Donation.fromJson(Map<String, dynamic> json) {
    final m = json['montant'] ?? json['amount'] ?? 0;
    return Donation(
      id: (json['id'] ?? json['@id'] ?? '').toString(),
      donorName: (json['donorName'] ?? json['clientNom'] ?? json['nom'] ?? '').toString(),
      montant: m is double ? m : (m is int ? m.toDouble() : double.tryParse(m.toString()) ?? 0),
      commandeId: (json['commandeId'] ?? json['commande'] ?? '').toString(),
      date: (json['date'] ?? json['createdAt'] ?? '').toString(),
      restaurantId: (json['restaurantId'] ?? '').toString(),
      raw: json,
    );
  }
}

class CagnotteStats {
  final double totalCagnotte;
  final int beneficiaires;
  final int repasDistribues;
  final int repasEnCours;
  final List<Donation> donations;

  CagnotteStats({
    this.totalCagnotte = 0,
    this.beneficiaires = 0,
    this.repasDistribues = 0,
    this.repasEnCours = 0,
    this.donations = const [],
  });

  factory CagnotteStats.fromJson(Map<String, dynamic> json) {
    return CagnotteStats(
      totalCagnotte: _toDouble(json['totalCagnotte'] ?? json['montant'] ?? 0),
      beneficiaires: json['beneficiaires'] ?? json['nbBeneficiaires'] ?? 0,
      repasDistribues: json['repasDistribues'] ?? json['nbRepasDistribues'] ?? 0,
      repasEnCours: json['repasEnCours'] ?? json['nbRepasEnCours'] ?? 0,
      donations: (json['donations'] as List?)?.map((e) => Donation.fromJson(e)).toList() ?? [],
    );
  }

  static double _toDouble(dynamic v) => v is double ? v : (v is int ? v.toDouble() : double.tryParse(v?.toString() ?? '') ?? 0);
}
