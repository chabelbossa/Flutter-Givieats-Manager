class Association {
  final String id;
  final String nom;
  final String description;
  final String logo;
  final String siteWeb;
  final String type;
  final Map<String, dynamic> raw;

  Association({
    this.id = '',
    this.nom = '',
    this.description = '',
    this.logo = '',
    this.siteWeb = '',
    this.type = '',
    this.raw = const {},
  });

  factory Association.fromJson(Map<String, dynamic> json) {
    return Association(
      id: (json['id'] ?? json['@id'] ?? '').toString(),
      nom: (json['nom'] ?? json['name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      logo: (json['logo'] ?? json['image'] ?? json['photoUrl'] ?? '').toString(),
      siteWeb: (json['siteWeb'] ?? json['website'] ?? json['url'] ?? '').toString(),
      type: (json['type'] ?? '').toString(),
      raw: json,
    );
  }
}

class ChiffreCle {
  final String id;
  final String label;
  final String value;
  final String icon;
  final String description;
  final Map<String, dynamic> raw;

  ChiffreCle({
    this.id = '',
    this.label = '',
    this.value = '',
    this.icon = '',
    this.description = '',
    this.raw = const {},
  });

  factory ChiffreCle.fromJson(Map<String, dynamic> json) {
    return ChiffreCle(
      id: (json['id'] ?? json['@id'] ?? '').toString(),
      label: (json['label'] ?? json['nom'] ?? '').toString(),
      value: (json['value'] ?? json['valeur'] ?? '').toString(),
      icon: (json['icon'] ?? json['icone'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      raw: json,
    );
  }
}

class InfoStat {
  final String id;
  final String label;
  final String value;
  final String description;
  final Map<String, dynamic> raw;

  InfoStat({
    this.id = '',
    this.label = '',
    this.value = '',
    this.description = '',
    this.raw = const {},
  });

  factory InfoStat.fromJson(Map<String, dynamic> json) {
    return InfoStat(
      id: (json['id'] ?? json['@id'] ?? '').toString(),
      label: (json['label'] ?? json['nom'] ?? '').toString(),
      value: (json['value'] ?? json['valeur'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      raw: json,
    );
  }
}
