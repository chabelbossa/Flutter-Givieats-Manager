class User {
  final String? id;
  final String prenom;
  final String nom;
  final String email;
  final String? telephone;
  final String role;
  final String? photoUrl;
  final bool isActive;
  final DateTime? createdAt;

  User({
    this.id,
    required this.prenom,
    required this.nom,
    required this.email,
    this.telephone,
    this.role = 'employe',
    this.photoUrl,
    this.isActive = true,
    this.createdAt,
  });

  String get fullName => '$prenom $nom';

  String get initials {
    final p = prenom.isNotEmpty ? prenom[0].toUpperCase() : '';
    final n = nom.isNotEmpty ? nom[0].toUpperCase() : '';
    return '$p$n';
  }

  bool get isParentAccount {
    final r = role.toLowerCase().replaceAll('role_', '');
    return r.contains('directeur') || r.contains('proprietaire') || r.contains('owner') || r.contains('admin');
  }

  bool get isChildAccount => !isParentAccount;

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id']?.toString(),
      prenom: json['prenom'] ?? json['firstName'] ?? '',
      nom: json['nom'] ?? json['lastName'] ?? '',
      email: json['email'] ?? '',
      telephone: json['telephone'] ?? json['phone'],
      role: json['role'] ?? json['roles']?.first ?? 'employe',
      photoUrl: json['photoUrl'] ?? json['photo'] ?? json['avatar'],
      isActive: json['isActive'] ?? json['active'] ?? true,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'prenom': prenom,
      'nom': nom,
      'email': email,
      if (telephone != null) 'telephone': telephone,
      'role': role,
      if (photoUrl != null) 'photoUrl': photoUrl,
      'isActive': isActive,
    };
  }

  User copyWith({
    String? id,
    String? prenom,
    String? nom,
    String? email,
    String? telephone,
    String? role,
    String? photoUrl,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return User(
      id: id ?? this.id,
      prenom: prenom ?? this.prenom,
      nom: nom ?? this.nom,
      email: email ?? this.email,
      telephone: telephone ?? this.telephone,
      role: role ?? this.role,
      photoUrl: photoUrl ?? this.photoUrl,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
