class FAQ {
  final String id;
  final String question;
  final String reponse;
  final String categorie;
  final int ordre;
  final Map<String, dynamic> raw;

  FAQ({
    this.id = '',
    this.question = '',
    this.reponse = '',
    this.categorie = '',
    this.ordre = 0,
    this.raw = const {},
  });

  factory FAQ.fromJson(Map<String, dynamic> json) {
    return FAQ(
      id: (json['id'] ?? json['@id'] ?? '').toString(),
      question: (json['question'] ?? json['titre'] ?? '').toString(),
      reponse: (json['reponse'] ?? json['answer'] ?? json['contenu'] ?? '').toString(),
      categorie: (json['categorie'] ?? json['category'] ?? '').toString(),
      ordre: json['ordre'] ?? json['position'] ?? 0,
      raw: json,
    );
  }
}
