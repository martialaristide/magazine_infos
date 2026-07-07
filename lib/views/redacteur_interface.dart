import 'package:flutter/material.dart';

import '../main.dart' show kRoseMagenta;
import '../modele/redacteur.dart';
import '../services/database_manager.dart';

/// Validation email un peu plus stricte (bonus) : format `texte@domaine.ext`.
bool emailValide(String email) {
  final regex = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$');
  return regex.hasMatch(email);
}

/// Ecran principal : formulaire d'ajout + liste des redacteurs avec
/// modification et suppression (CRUD complet).
class RedacteurInterface extends StatefulWidget {
  const RedacteurInterface({super.key});

  @override
  State<RedacteurInterface> createState() => _RedacteurInterfaceState();
}

class _RedacteurInterfaceState extends State<RedacteurInterface> {
  // Controleurs du formulaire d'ajout.
  final TextEditingController _nomController = TextEditingController();
  final TextEditingController _prenomController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  // Acces a la base de donnees.
  final DatabaseManager _db = DatabaseManager();

  // Liste complete chargee depuis la base.
  List<Redacteur> _redacteurs = [];

  // Recherche locale (bonus).
  final TextEditingController _rechercheController = TextEditingController();
  bool _rechercheActive = false;
  String _recherche = '';

  /// Liste filtree selon le texte de recherche (nom, prenom ou email).
  List<Redacteur> get _redacteursFiltres {
    if (_recherche.trim().isEmpty) return _redacteurs;
    final q = _recherche.toLowerCase();
    return _redacteurs.where((r) {
      return r.nom.toLowerCase().contains(q) ||
          r.prenom.toLowerCase().contains(q) ||
          r.email.toLowerCase().contains(q);
    }).toList();
  }

  @override
  void initState() {
    super.initState();
    _chargerRedacteurs();
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _emailController.dispose();
    _rechercheController.dispose();
    super.dispose();
  }

  /// Initialise la base et charge tous les redacteurs dans l'etat.
  Future<void> _chargerRedacteurs() async {
    await _db.initialisation();
    final liste = await _db.getAllRedacteurs();
    setState(() {
      _redacteurs = liste;
    });
  }

  /// Petit utilitaire pour afficher un message en bas de l'ecran.
  void _afficherMessage(String message, {bool erreur = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: erreur ? Colors.red : Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // CREATE
  // ---------------------------------------------------------------------------
  Future<void> _ajouterRedacteur() async {
    final nom = _nomController.text.trim();
    final prenom = _prenomController.text.trim();
    final email = _emailController.text.trim();

    if (nom.isEmpty || prenom.isEmpty || email.isEmpty) {
      _afficherMessage('Veuillez remplir tous les champs.', erreur: true);
      return;
    }
    // Bonus : validation email plus stricte.
    if (!emailValide(email)) {
      _afficherMessage('Adresse email invalide.', erreur: true);
      return;
    }

    final nouveau = Redacteur.sansId(nom: nom, prenom: prenom, email: email);
    await _db.insertRedacteur(nouveau);
    await _chargerRedacteurs();

    _nomController.clear();
    _prenomController.clear();
    _emailController.clear();

    _afficherMessage('Redacteur ajoute avec succes.');
  }

  /// Bonus "vider tout" : supprime tous les redacteurs apres confirmation.
  Future<void> _viderTout() async {
    final messenger = ScaffoldMessenger.of(context);
    final bool? confirme = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Tout supprimer'),
          content: const Text(
            'Voulez-vous vraiment supprimer TOUS les redacteurs ?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Tout supprimer'),
            ),
          ],
        );
      },
    );

    if (confirme == true) {
      await _db.deleteAllRedacteurs();
      await _chargerRedacteurs();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Tous les redacteurs ont ete supprimes.'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // UPDATE
  // ---------------------------------------------------------------------------
  Future<void> _ouvrirDialogueModification(Redacteur r) async {
    // On capture le messenger avant tout await (le context pourrait changer).
    final messenger = ScaffoldMessenger.of(context);

    // Le dialogue (StatefulWidget dedie) gere lui-meme ses controleurs et
    // renvoie le Redacteur modifie, ou null si annule.
    final Redacteur? modifie = await showDialog<Redacteur>(
      context: context,
      builder: (_) => _DialogueModification(redacteur: r),
    );

    // Travail async APRES la fermeture du dialogue.
    if (modifie != null) {
      await _db.updateRedacteur(modifie);
      await _chargerRedacteurs();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Redacteur modifie.'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // DELETE
  // ---------------------------------------------------------------------------
  Future<void> _confirmerSuppression(Redacteur r) async {
    final messenger = ScaffoldMessenger.of(context);
    final bool? confirme = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Confirmer la suppression'),
          content: Text(
            'Voulez-vous vraiment supprimer ${r.nom} ${r.prenom} ?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Supprimer'),
            ),
          ],
        );
      },
    );

    // Travail async APRES la fermeture du dialogue.
    if (confirme == true) {
      await _db.deleteRedacteur(r.id!);
      await _chargerRedacteurs();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Redacteur supprime.'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  // ---------------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: kRoseMagenta,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.menu),
          onPressed: () {},
        ),
        // Bonus recherche : la loupe transforme le titre en champ de recherche.
        title: _rechercheActive
            ? TextField(
                controller: _rechercheController,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                cursorColor: Colors.white,
                decoration: const InputDecoration(
                  hintText: 'Rechercher...',
                  hintStyle: TextStyle(color: Colors.white70),
                  border: InputBorder.none,
                ),
                onChanged: (valeur) => setState(() => _recherche = valeur),
              )
            : const Text('Gestion des redacteurs'),
        actions: [
          IconButton(
            icon: Icon(_rechercheActive ? Icons.close : Icons.search),
            tooltip: _rechercheActive ? 'Fermer la recherche' : 'Rechercher',
            onPressed: () {
              setState(() {
                if (_rechercheActive) {
                  _rechercheActive = false;
                  _recherche = '';
                  _rechercheController.clear();
                } else {
                  _rechercheActive = true;
                }
              });
            },
          ),
          // Bonus "vider tout" : visible seulement s'il y a des redacteurs.
          if (_redacteurs.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: 'Tout supprimer',
              onPressed: _viderTout,
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _nomController,
              decoration: const InputDecoration(
                labelText: 'Nom',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _prenomController,
              decoration: const InputDecoration(
                labelText: 'Prenom',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: kRoseMagenta,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _ajouterRedacteur,
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un Redacteur'),
            ),
            const SizedBox(height: 16),
            const Divider(),
            Expanded(
              child: _redacteursFiltres.isEmpty
                  ? Center(
                      child: Text(
                        _recherche.trim().isEmpty
                            ? 'Aucun redacteur pour le moment.'
                            : 'Aucun resultat pour "$_recherche".',
                        style: const TextStyle(color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _redacteursFiltres.length,
                      itemBuilder: (context, index) {
                        final r = _redacteursFiltres[index];
                        return Card(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            title: Text(
                              '${r.nom} ${r.prenom}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold),
                            ),
                            subtitle: Text(
                              r.email,
                              style: const TextStyle(color: Colors.grey),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit,
                                      color: kRoseMagenta),
                                  onPressed: () =>
                                      _ouvrirDialogueModification(r),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.red),
                                  onPressed: () => _confirmerSuppression(r),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Dialogue de modification d'un redacteur.
///
/// C'est un StatefulWidget dedie : il cree ses TextEditingController dans
/// initState et les libere dans dispose(). Ainsi le framework gere leur cycle
/// de vie au bon moment (evite l'erreur "used after being disposed" quand le
/// dialogue se ferme en animation).
class _DialogueModification extends StatefulWidget {
  final Redacteur redacteur;

  const _DialogueModification({required this.redacteur});

  @override
  State<_DialogueModification> createState() => _DialogueModificationState();
}

class _DialogueModificationState extends State<_DialogueModification> {
  late final TextEditingController _nomCtrl;
  late final TextEditingController _prenomCtrl;
  late final TextEditingController _emailCtrl;

  @override
  void initState() {
    super.initState();
    _nomCtrl = TextEditingController(text: widget.redacteur.nom);
    _prenomCtrl = TextEditingController(text: widget.redacteur.prenom);
    _emailCtrl = TextEditingController(text: widget.redacteur.email);
  }

  @override
  void dispose() {
    _nomCtrl.dispose();
    _prenomCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  void _enregistrer() {
    final nom = _nomCtrl.text.trim();
    final prenom = _prenomCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    if (nom.isEmpty || prenom.isEmpty || email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez remplir tous les champs.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    // Bonus : validation email plus stricte.
    if (!emailValide(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Adresse email invalide.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    // On renvoie le redacteur modifie en conservant l'id existant.
    Navigator.pop(
      context,
      Redacteur(
        id: widget.redacteur.id,
        nom: nom,
        prenom: prenom,
        email: email,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Modifier Redacteur'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nomCtrl,
              decoration: const InputDecoration(labelText: 'Nom'),
            ),
            TextField(
              controller: _prenomCtrl,
              decoration: const InputDecoration(labelText: 'Prenom'),
            ),
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: kRoseMagenta,
            foregroundColor: Colors.white,
          ),
          onPressed: _enregistrer,
          child: const Text('Enregistrer'),
        ),
      ],
    );
  }
}
