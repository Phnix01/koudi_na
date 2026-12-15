import '../../data/models/transaction.dart';
import '../../data/models/type_mouvement.dart';

/// Part des entrées du mois à partir de laquelle une dépense est traitée
/// comme ponctuelle (loyer, envoi à la famille, gros achat) plutôt que
/// comme une dépense du quotidien.
const seuilDepensePonctuelle = 0.10;

/// Dépenses du mois attendues à la fin du mois : ce qui est déjà dépensé,
/// plus le rythme des dépenses du quotidien prolongé sur les jours
/// restants.
///
/// Les dépenses ponctuelles comptent une fois, sans être multipliées. Les
/// prolonger reviendrait à payer le loyer chaque semaine : un loyer réglé
/// le 1er annoncerait un mois « au-dessus des entrées » pendant des jours.
/// Sont ponctuelles l'épargne ([categoriesEpargne]), les opérations
/// créées par une récurrence et toute dépense d'au moins
/// [seuilDepensePonctuelle] des entrées du mois.
///
/// [depensesDuMois] ne contient que les dépenses du mois ; [ecoules] va de
/// 1 à [jours]. Pour un mois terminé, c'est le total réel.
int projeterFinDeMois({
  required Iterable<Transaction> depensesDuMois,
  required Set<String> categoriesEpargne,
  required int entrees,
  required int ecoules,
  required int jours,
}) {
  var total = 0;
  var quotidien = 0;
  for (final t in depensesDuMois) {
    if (t.type != TypeMouvement.depense) continue;
    total += t.montant;
    final ponctuelle =
        categoriesEpargne.contains(t.categorieId) ||
        t.recurrenteId != null ||
        (entrees > 0 && t.montant >= entrees * seuilDepensePonctuelle);
    if (!ponctuelle) quotidien += t.montant;
  }
  if (ecoules <= 0) return 0;
  if (ecoules >= jours) return total;
  return total + (quotidien / ecoules * (jours - ecoules)).round();
}
