/// Modele representant un redacteur du magazine.
///
/// Un redacteur possede un identifiant (genere automatiquement par SQLite),
/// un nom, un prenom et une adresse email.
class Redacteur {
  /// Cle primaire auto-incrementee. `null` tant que l'objet n'est pas encore
  /// enregistre en base de donnees.
  final int? id;
  final String nom;
  final String prenom;
  final String email;

  /// Constructeur principal (avec id), utilise notamment lors de la
  /// reconstruction d'un objet deja present en base.
  Redacteur({
    this.id,
    required this.nom,
    required this.prenom,
    required this.email,
  });

  /// Constructeur nomme sans id : pour un nouveau redacteur dont l'id sera
  /// genere par la base lors de l'insertion.
  Redacteur.sansId({
    required this.nom,
    required this.prenom,
    required this.email,
  }) : id = null;

  /// Convertit l'objet en `Map` pour l'insertion / mise a jour SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nom': nom,
      'prenom': prenom,
      'email': email,
    };
  }

  /// Reconstruit un [Redacteur] a partir d'une ligne SQLite (Map).
  factory Redacteur.fromMap(Map<String, dynamic> map) {
    return Redacteur(
      id: map['id'] as int?,
      nom: map['nom'] as String,
      prenom: map['prenom'] as String,
      email: map['email'] as String,
    );
  }

  @override
  String toString() => 'Redacteur(id: $id, nom: $nom, prenom: $prenom, email: $email)';
}
