# Koudi Na — Guide de déploiement Google Play (Android)

*XNOVA Systems · Flutter 3.50.1 · applicationId `com.xnovasystems.koudi_na` · version `1.2.0+4`*

Les textes de la fiche (nom, description, mots-clés, FR et EN) sont dans [FICHE_STORE.md](FICHE_STORE.md). Ce guide est le pendant Android de [DEPLOIEMENT_IOS.md](DEPLOIEMENT_IOS.md) ; les deux partagent la même politique de confidentialité et la même fiche produit.

## État du projet

Déjà fait dans le dépôt :

- Signature de release configurée (`android/app/build.gradle.kts` charge `android/key.properties`, qui pointe vers un keystore). **Avant le premier build**, voir la section 1 : le keystore et `key.properties` existent déjà sur cette machine mais ne sont *pas* dans git (volontairement — voir pourquoi ci-dessous) et doivent être sauvegardés ailleurs.
- `android:screenOrientation="portrait"` posé sur `MainActivity` (cohérent avec le choix portrait-only pris côté iOS).
- `applicationId = "com.xnovasystems.koudi_na"` (confirmé — différent du bundle iOS `com.xnovasystems.koudiNa` uniquement parce qu'Apple interdit le `_`).
- `minSdk`/`targetSdk`/`compileSdk` gérés automatiquement par le plugin Gradle de Flutter (actuellement 24 / 36 / 36 avec Flutter 3.50.1) : rien à fixer à la main, ils suivent la version de Flutter installée.

Reste à faire, hors code : compte Google Play Console, fiche store complète, captures d'écran, questionnaires (voir section 3).

## 1. Signature de release — à sauvegarder immédiatement

Un keystore **`android/upload-keystore.jks`** a été généré pour XNOVA Systems (alias `koudi_na_upload`, validité 10 000 jours). Les mots de passe sont dans **`android/key.properties`** (fichier local, non versionné : `android/key.properties`, `android/*.jks` sont dans `.gitignore`).

**Pourquoi ces deux fichiers ne sont pas dans git** : un keystore de release contient la clé privée qui signe l'app ; s'il fuite dans l'historique git (même supprimé plus tard, l'historique le garde), n'importe qui peut publier une mise à jour malveillante qui se fait passer pour Koudi Na. Et si ce fichier est perdu sans sauvegarde, il devient impossible de publier une nouvelle version de l'app sous le même listing Google Play.

**À faire dès maintenant, avant de continuer** :
1. Copier `android/upload-keystore.jks` et `android/key.properties` vers un gestionnaire de mots de passe ou un stockage chiffré de l'équipe XNOVA (pas seulement sur ce Mac).
2. Si plusieurs personnes doivent pouvoir builder une release, leur transmettre ces deux fichiers par un canal sécurisé (jamais par e-mail en clair ni par Slack public) ; chacun les place à l'identique sous `android/`.
3. Lors de la création de la fiche sur Play Console, **activer Play App Signing** (actif par défaut pour toute nouvelle app) : Google conserve alors la clé de signature finale de l'app, et la clé d'upload (celle de ce keystore) peut être régénérée par Google si elle est perdue — ce qui n'est pas possible sans Play App Signing.

## 2. Construire et envoyer

Google Play exige un **Android App Bundle (.aab)**, pas un APK, pour toute nouvelle app :

```bash
cd /Users/a1111/Developer/koudi_na
flutter clean
flutter pub get
dart run flutter_launcher_icons        # seulement si l'icône a changé
flutter build appbundle --release
```

Résultat : `build/app/outputs/bundle/release/app-release.aab`.

**Version et build** : `pubspec.yaml` → `version: 1.1.0+2` ; `1.1.0` devient le nom de version visible, `2` devient le `versionCode`. **Le `versionCode` doit augmenter à chaque upload**, exactement comme le build number iOS — les deux peuvent d'ailleurs rester synchronisés en incrémentant le même nombre après le `+` dans `pubspec.yaml` pour les deux plateformes à la fois.

**Upload** : Play Console → votre app → *Production* (ou *Test interne* d'abord, recommandé) → *Créer une version* → glisser le `.aab`.

**Test avant publication** : créer une piste de *test interne* (jusqu'à 100 testeurs par e-mail, pas de délai de review), installer sur un téléphone Android réel en mode avion : onboarding, saisie, graphiques, export CSV via le partage, import CSV via le sélecteur de fichiers, changement de langue. Promouvoir ensuite vers *Production*.

## 3. Fiche Google Play Console

Textes et visuels prêts au format fastlane `supply` dans `android/fastlane/metadata/android/{fr-FR,en-US}/` (titre, description courte, description complète, notes de version `changelogs/<versionCode>.txt`, `images/icon.png`, `images/featureGraphic.png`, `images/phoneScreenshots/`). Visuels régénérables avec `test/store_screenshots/generer_android.sh`.

| Élément | Exigence Google | Koudi Na |
|---|---|---|
| Nom de l'app | 30 caractères max | `title.txt` (28) |
| Description courte | 80 caractères max | `short_description.txt` (78) |
| Description complète | 4000 caractères max, pas de liste de mots-clés | `full_description.txt` (~3 200 FR, ~2 900 EN) |
| Icône | 512×512, PNG 32 bits, ≤ 1 Mo, sans coins arrondis (Google applique son masque) | `images/icon.png` |
| Image de présentation | **Obligatoire**, 1024×500, JPEG ou PNG 24 bits sans alpha | `images/featureGraphic.png` (une par langue) |
| Captures téléphone | 2 à 8 ; JPEG/PNG 24 bits ; côtés 320–3840 px ; grand côté ≤ 2× le petit. Pour être mis en avant : ≥ 4 captures d'au moins 1080 px en 9:16 | 6 × 1080×1920 par langue, cadre Android (pas d'iPhone) |
| Captures tablette 7" / 10" | Optionnelles | non fournies |
| Catégorie | | **Finance** ; tags : budget, finances personnelles |
| E-mail de contact | Obligatoire, public | `contact@xnovasystems.com` (alias vers la boîte omarfarouk@) |
| Site web | Optionnel | `https://xnovasystems.com/apps/koudi-na.html` |
| Politique de confidentialité | Obligatoire | FR `https://xnovasystems.com/apps/koudi-na/privacy.html`, EN `https://xnovasystems.com/en/apps/koudi-na/privacy.html` |

### Contenu de l'application (Règles → Contenu de l'application)

- **Politique de confidentialité** : URL ci-dessus.
- **Accès à l'application** : « Toutes les fonctionnalités sont disponibles sans accès spécial » (aucun compte).
- **Annonces** : « Non, mon application ne contient pas d'annonces ».
- **Classification du contenu (IARC)** : catégorie « Utilitaires, productivité, communication ou autre » ; réponses non à tout (violence, sexualité, langage, substances, jeux d'argent, interactions entre utilisateurs, partage de position, achats numériques). Résultat attendu : PEGI 3 / Tout public.
- **Public cible** : 18 ans et plus ; l'app n'attire pas particulièrement les enfants.
- **Sécurité des données** : « Non » à la collecte et au partage de données (aucune donnée ne quitte l'appareil, aucune requête réseau). Le questionnaire s'arrête là.
- **Fonctionnalités financières** : déclarer un outil de gestion de budget / finances personnelles. L'app ne propose ni prêt, ni paiement, ni banque, ni crypto, ni investissement, et n'est reliée à aucun compte bancaire.
- **Applications gouvernementales**, **santé**, **actualités** : non.
- **Permissions** : seulement `POST_NOTIFICATIONS` (rappels) et `RECEIVE_BOOT_COMPLETED` (reprogrammer les rappels après redémarrage). Alarmes inexactes, donc ni `SCHEDULE_EXACT_ALARM` ni `USE_EXACT_ALARM` : aucune déclaration de permission sensible.

### Compte personnel : règle des 12 testeurs

Compte Play personnel créé après le 13/11/2023 : avant l'accès à la production, un **test fermé** doit garder **au moins 12 testeurs inscrits pendant 14 jours d'affilée** (le compteur repart si on passe sous 12). Viser 15 à 20 testeurs. Le **test interne** (jusqu'à 100 testeurs, sans examen) sert à vérifier l'app tout de suite ; le test fermé est celui qui compte pour les 14 jours. Un compte organisation n'est pas soumis à cette règle ; l'app pourra y être transférée plus tard.

### Version de Flutter

Le projet se construit avec **Flutter 3.50.1** (`~/Developer/flutter`), Gradle 9.5.0, AGP 9.3.1 et Kotlin 2.4.20 : c'est le standard de `~/Developer/CLAUDE.md`, à ne pas rétrograder. Le build iOS 1.2.0 (4), envoyé à Apple le 28/11/2026, avait été compilé avec Flutter 3.41.7.

Ce que la migration a changé (13/12/2026) :
- `phosphor_flutter` (abandonné, incompatible) est remplacé par `lib/core/icons/phosphor.dart` et les polices de `assets/fonts/phosphor/`. Pour ajouter une icône, la déclarer dans ce fichier avec son code.
- `file_picker` 13, `share_plus` 13 et `package_info_plus` 10 : les versions précédentes ne compilent pas avec AGP 9 et `android.builtInKotlin=false`.
- « Core library desugaring » activé dans `android/app/build.gradle.kts`, exigé par `flutter_local_notifications`.

Images de la fiche : `bash test/store_screenshots/generer_android.sh`.

## 4. Points communs avec iOS à garder synchronisés

- **Politique de confidentialité** : même page, même contenu FR/EN pour les deux stores (voir DEPLOIEMENT_IOS.md section 4). Toute modification du texte doit être republiée aux deux endroits (Réglages → À propos dans l'app pointe vers une seule URL partagée entre iOS et Android, dans `lib/ui/screens/reglages_screen.dart`).
- **Contact** : même adresse `contact@xnovasystems.com` utilisée dans l'app, les deux fiches store et la politique de confidentialité.
- **Version marketing** : garder `1.2.0` identique sur les deux plateformes au lancement ; les numéros de build (`+N`) peuvent diverger ensuite selon le rythme de publication de chaque store.
- **Formulations à éviter** : le tableau de la section 5 de `DEPLOIEMENT_IOS.md` s'applique aussi à la fiche Google Play (mêmes risques de rejet : promesses chiffrées, mots « wallet »/« banque », marques tierces dans les mots-clés, mentions Android/iOS croisées à retirer selon la plateforme).

## 5. Checklist finale avant publication

1. Keystore et `key.properties` sauvegardés hors de cette machine (section 1). **(à faire avant tout — bloquant)**
2. Play App Signing activé sur la fiche Play Console.
3. `flutter build appbundle --release` sans erreur ; `.aab` signé avec le bon keystore (vérifiable avec `jarsigner -verify` ou en comparant l'empreinte SHA-256 affichée par Play Console à celle du keystore).
4. `pubspec.yaml` `versionCode` incrémenté si une version a déjà été envoyée.
5. Testé en piste interne sur un appareil Android réel (FR et EN, onboarding, export + import CSV, mode avion).
6. Fiche complète : nom, descriptions courte/longue, catégorie Finance, icône 512×512, feature graphic 1024×500, captures Android réelles (FR et EN), e-mail de contact fonctionnel, URL politique de confidentialité en ligne.
7. Data safety = aucune collecte/partage, classification de contenu IARC remplie, audience cible réglée, publicités = non.
8. Soumission pour review (délai Google Play généralement de quelques heures à quelques jours, variable).
