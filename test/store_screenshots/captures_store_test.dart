// Visuels des stores, rendus à partir du vrai code de l'app avec des
// données de démonstration :
// - iOS : captures iPhone 6,9 pouces (1320×2868), test/store_screenshots/generer.sh
// - Android : captures 1080×1920, feature graphic 1024×500 et icône
//   512×512 pour Google Play, test/store_screenshots/generer_android.sh
//
// Ce n'est pas un test de non-régression : il ne tourne que sur demande.
// ignore_for_file: depend_on_referenced_packages

import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart' show Intl;
import 'package:koudi_na/core/constants/devises.dart';
import 'package:koudi_na/core/constants/hive_boxes.dart';
import 'package:koudi_na/core/theme/app_theme.dart';
import 'package:koudi_na/core/utils/formatters.dart';
import 'package:koudi_na/data/hive_init.dart';
import 'package:koudi_na/data/models/transaction.dart';
import 'package:koudi_na/data/models/type_mouvement.dart';
import 'package:koudi_na/data/repositories/reglages_repository.dart';
import 'package:koudi_na/data/repositories/transaction_repository.dart';
import 'package:koudi_na/l10n/app_localizations.dart';
import 'package:koudi_na/logic/providers/navigation_provider.dart';
import 'package:koudi_na/ui/screens/badges_screen.dart';
import 'package:koudi_na/ui/screens/saisie_screen.dart';
import 'package:koudi_na/ui/shell/app_shell.dart';
import 'package:koudi_na/ui/widgets/devise_selecteur_feuille.dart';
import 'package:koudi_na/ui/widgets/koudi/numeric_keypad.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

/// `fr` (FCFA, Niamey) ou `en` (USD), choisi par generer.sh.
const langue = String.fromEnvironment('LANGUE_CAPTURES', defaultValue: 'fr');
const sortie = String.fromEnvironment('SORTIE_CAPTURES', defaultValue: 'build/captures_store');
/// `ios` ou `android`.
const plateforme = String.fromEnvironment('PLATEFORME_CAPTURES', defaultValue: 'ios');
final fr = langue == 'fr';
final android = plateforme == 'android';

const fond = Color(0xFFF5F5F2);
const encre = Color(0xFF111113);
const accent = Color(0xFF0E7A4F);

/// Mise en page d'une capture : toile, téléphone et titre.
class Gabarit {
  const Gabarit({
    required this.toile,
    required this.ratio,
    required this.ecran,
    required this.encarts,
    required this.bord,
    required this.largeurTelephone,
    required this.rayonEcran,
    required this.basTelephone,
    required this.hautTitre,
    required this.tailleTitre,
    required this.tailleSousTitre,
    required this.espaceSousTitre,
  });

  /// Taille logique de l'image ; × [ratio] = pixels.
  final Size toile;
  final double ratio;

  /// Écran du téléphone simulé, en points, et ses encarts système.
  final Size ecran;
  final EdgeInsets encarts;
  final double bord;
  final double largeurTelephone;
  final double rayonEcran;
  final double basTelephone;
  final double hautTitre;
  final double tailleTitre;
  final double tailleSousTitre;
  final double espaceSousTitre;

  double get echelle => (largeurTelephone - 2 * bord) / ecran.width;
}

// iPhone 6,9" : 440×956 points × 3 = 1320×2868 pixels.
const gabaritIos = Gabarit(
  toile: Size(440, 956),
  ratio: 3,
  ecran: Size(390, 844),
  encarts: EdgeInsets.only(top: 47, bottom: 34),
  bord: 9,
  largeurTelephone: 340,
  rayonEcran: 47,
  basTelephone: 26,
  hautTitre: 58,
  tailleTitre: 33,
  tailleSousTitre: 16,
  espaceSousTitre: 12,
);

// Google Play : 450×800 points × 2,4 = 1080×1920 pixels (9:16), téléphone
// Android générique 412×892 dp (barre d'état 36, barre gestuelle 24).
const gabaritAndroid = Gabarit(
  toile: Size(450, 800),
  ratio: 2.4,
  ecran: Size(412, 892),
  encarts: EdgeInsets.only(top: 36, bottom: 24),
  bord: 7,
  largeurTelephone: 304,
  rayonEcran: 28,
  basTelephone: 18,
  hautTitre: 30,
  tailleTitre: 26,
  tailleSousTitre: 14,
  espaceSousTitre: 8,
);

final gabarit = android ? gabaritAndroid : gabaritIos;

class _FauxChemins extends PathProviderPlatform with MockPlatformInterfaceMixin {
  @override
  Future<String?> getApplicationDocumentsPath() async => '.dart_tool/_hive_captures_$langue';
}

Future<void> _police(String famille, String asset) async {
  final loader = FontLoader(famille)..addFont(rootBundle.load(asset));
  await loader.load();
}

class Capture {
  const Capture(this.nom, this.titre, this.sousTitre, this.ecran, {this.onglet, this.preparer});
  final String nom;
  final String titre;
  final String sousTitre;
  final Widget Function() ecran;
  final int? onglet;
  final Future<void> Function(WidgetTester tester)? preparer;
}

Future<void> main() async {
  // Lancé seulement par generer.sh : un `flutter test` ordinaire l'ignore.
  if (!const bool.hasEnvironment('LANGUE_CAPTURES')) {
    test('captures store (generer.sh)', () {}, skip: 'lancer test/store_screenshots/generer.sh');
    return;
  }
  TestWidgetsFlutterBinding.ensureInitialized();
  final dossierHive = Directory('.dart_tool/_hive_captures_$langue');
  if (dossierHive.existsSync()) dossierHive.deleteSync(recursive: true);
  PathProviderPlatform.instance = _FauxChemins();
  GoogleFonts.config.allowRuntimeFetching = false;
  PackageInfo.setMockInitialValues(appName: 'Koudi Na', packageName: 'k', version: '1.2.0', buildNumber: '3', buildSignature: '');
  await initializeDateFormatting(langue);
  await _police('PhosphorRegular', 'assets/fonts/phosphor/Phosphor-Regular.ttf');
  await _police('PhosphorBold', 'assets/fonts/phosphor/Phosphor-Bold.ttf');
  await _police('PhosphorFill', 'assets/fonts/phosphor/Phosphor-Fill.ttf');

  // Geist chargée avant le premier rendu : sinon la première image est
  // dessinée avec la police de test, plus large, et déborde.
  for (final graisse in [FontWeight.w400, FontWeight.w500, FontWeight.w600, FontWeight.w700]) {
    GoogleFonts.geist(fontWeight: graisse);
  }
  await GoogleFonts.pendingFonts();
  // Police de secours (« Geist », déclarée par google_fonts) pour les
  // symboles absents de Geist, comme ₦ : un vrai téléphone prend la sienne.
  final secours = File('/System/Library/Fonts/Supplemental/Arial Unicode.ttf');
  if (secours.existsSync()) {
    await (FontLoader('Geist')..addFont(secours.readAsBytes().then(ByteData.sublistView))).load();
  }

  await initialiserHive();
  final reglages = ReglagesRepository();
  await reglages.enregistrerLangue(langue);
  await reglages.enregistrerDevise(fr ? 'XOF' : 'USD');
  appliquerDeviseGlobale(deviseDepuisCode(fr ? 'XOF' : 'USD'));
  Intl.defaultLocale = langue;
  await reglages.marquerDidacticielVu();
  await Hive.box<String>(HiveBoxes.gamification).putAll({
    'serie_courante': '34',
    'serie_record': '34',
    'derniere_activite': DateTime.now().toIso8601String(),
    'badges_debloques': 'premiere_transaction,serie_3,serie_7,serie_30,transactions_50,mois_equilibre',
  });
  await _donneesDemo();

  final capturesFr = <Capture>[
    Capture('01_accueil', 'La règle 40/25/35\ncadre ton mois', 'Épargne · Famille · Vie', () => const AppShell(), onglet: 0),
    Capture('02_saisie', 'Note une dépense\nen quelques secondes', 'Montant, catégorie, compte. C’est noté.',
        () => const SaisieScreen.nouvelle(type: TypeMouvement.depense),
        preparer: (t) => _taper(t, '2500')),
    Capture('03_analyse', 'Vois où part\nton argent', 'Mois par mois, catégorie par catégorie', () => const AppShell(), onglet: 2),
    Capture('04_journal', 'Cash, banque,\nmobile money', 'Tous tes comptes au même endroit', () => const AppShell(), onglet: 1),
    Capture('05_devises', 'Plus de 150 devises,\nla tienne aussi', 'Franc CFA, euro, dollar, dirham…',
        () => const _AvecSelecteurDevise(child: AppShell()), onglet: 3),
    Capture('06_serie', 'Garde le rythme,\ngagne des médailles', '100\u00A0% hors ligne · sans inscription · sans pub',
        () => const BadgesScreen()),
  ];
  final capturesEn = <Capture>[
    Capture('01_home', 'The 40/25/35 rule\nshapes your month', 'Savings · Family · Living', () => const AppShell(), onglet: 0),
    Capture('02_entry', 'Log an expense\nin seconds', 'Amount, category, account. Done.',
        () => const SaisieScreen.nouvelle(type: TypeMouvement.depense),
        preparer: (t) => _taper(t, '14')),
    Capture('03_insights', 'See where your\nmoney goes', 'Month by month, category by category', () => const AppShell(), onglet: 2),
    Capture('04_journal', 'Cash, bank,\nmobile money', 'Every account in one place', () => const AppShell(), onglet: 1),
    Capture('05_currencies', '150+ currencies,\nyours included', 'Dollar, euro, pound, CFA franc…',
        () => const _AvecSelecteurDevise(child: AppShell()), onglet: 3),
    Capture('06_streak', 'Keep your streak,\nearn medals', '100% offline · no sign-up · no ads', () => const BadgesScreen()),
  ];

  final captures = fr ? capturesFr : capturesEn;
  for (final (i, c) in captures.indexed) {
    testWidgets(c.nom, (tester) async {
      final cle = await _preparerVue(tester, gabarit.toile, gabarit.ratio);
      await tester.pumpWidget(RepaintBoundary(key: cle, child: _Composition(capture: c)));
      await _stabiliser(tester);
      await c.preparer?.call(tester);
      await _stabiliser(tester);
      expect(tester.takeException(), isNull);
      // Android (fastlane supply) : 1_accueil.png… dans phoneScreenshots/.
      final chemin = android
          ? '$sortie/android/$langue/phoneScreenshots/${i + 1}_${c.nom.substring(3)}.rgba'
          : '$sortie/$langue/${c.nom}.rgba';
      await _enregistrer(tester, cle, chemin, gabarit.ratio);
    });
  }

  if (!android) return;

  testWidgets('featureGraphic', (tester) async {
    const taille = Size(512, 250);
    final cle = await _preparerVue(tester, taille, 2);
    final icone = File(_cheminIcone).readAsBytesSync();
    await tester.pumpWidget(RepaintBoundary(key: cle, child: _FeatureGraphic(icone: icone)));
    await _stabiliser(tester);
    expect(tester.takeException(), isNull);
    await _enregistrer(tester, cle, '$sortie/android/$langue/featureGraphic.rgba', 2);
  });

  testWidgets('icon', (tester) async {
    // Icône 1024 réduite à 512 (filtrage haute qualité), sans coins
    // arrondis : Google Play applique son propre masque. Alpha conservé.
    await tester.runAsync(() async {
      final codec = await ui.instantiateImageCodec(File(_cheminIcone).readAsBytesSync());
      final source = (await codec.getNextFrame()).image;
      final enregistreur = ui.PictureRecorder();
      Canvas(enregistreur).drawImageRect(
        source,
        Rect.fromLTWH(0, 0, source.width.toDouble(), source.height.toDouble()),
        const Rect.fromLTWH(0, 0, 512, 512),
        Paint()..filterQuality = FilterQuality.high,
      );
      final image = await enregistreur.endRecording().toImage(512, 512);
      await _ecrireRgba(image, '$sortie/android/$langue/icon.rgba', alpha: true);
    });
  });
}

const _cheminIcone = 'ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png';

Future<GlobalKey> _preparerVue(WidgetTester tester, Size taille, double ratio) async {
  tester.view.physicalSize = taille * ratio;
  tester.view.devicePixelRatio = ratio;
  addTearDown(tester.view.reset);
  return GlobalKey();
}

Future<void> _stabiliser(WidgetTester tester) async {
  await tester.runAsync(() => GoogleFonts.pendingFonts());
  await tester.pump(const Duration(seconds: 2));
  await tester.pumpAndSettle();
  // Les images (médailles) se décodent hors de l'horloge simulée du test.
  await tester.runAsync(() async {
    for (final element in find.byType(Image).evaluate()) {
      await precacheImage((element.widget as Image).image, element);
    }
  });
  await tester.pumpAndSettle();
}

Future<void> _taper(WidgetTester tester, String chiffres) async {
  for (final c in chiffres.split('')) {
    await tester.tap(find.descendant(of: find.byType(NumericKeypad), matching: find.bySemanticsLabel(c)));
    await tester.pump();
  }
}

/// Ouvre la feuille de choix de devise par-dessus l'écran, comme depuis
/// Réglages.
class _AvecSelecteurDevise extends StatefulWidget {
  const _AvecSelecteurDevise({required this.child});
  final Widget child;

  @override
  State<_AvecSelecteurDevise> createState() => _AvecSelecteurDeviseState();
}

class _AvecSelecteurDeviseState extends State<_AvecSelecteurDevise> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => ouvrirSelecteurDevise(context, actuelle: deviseCourante),
    );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Pixels bruts RGBA : rgba_vers_png.py les écrit en PNG RGB (sans
/// alpha), ou RGBA si un fichier `.alpha` les accompagne.
Future<void> _enregistrer(WidgetTester tester, GlobalKey cle, String chemin, double ratio) async {
  final boundary = cle.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    await _ecrireRgba(await boundary.toImage(pixelRatio: ratio), chemin);
  });
}

Future<void> _ecrireRgba(ui.Image image, String chemin, {bool alpha = false}) async {
  final octets = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  File(chemin)
    ..createSync(recursive: true)
    ..writeAsBytesSync(octets!.buffer.asUint8List());
  File('$chemin.taille').writeAsStringSync('${image.width}x${image.height}');
  if (alpha) File('$chemin.alpha').writeAsStringSync('');
}

class _Composition extends StatelessWidget {
  const _Composition({required this.capture});
  final Capture capture;

  @override
  Widget build(BuildContext context) {
    final g = gabarit;
    final toile = g.toile;
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: fond,
        child: SizedBox.fromSize(
          size: toile,
          child: Stack(
            children: [
              Positioned(
                left: 24,
                right: 24,
                top: g.hautTitre,
                child: Column(
                  children: [
                    Text(
                      capture.titre,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      style: GoogleFonts.geist(
                        fontSize: g.tailleTitre,
                        height: 1.12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.9,
                        color: encre,
                      ),
                    ),
                    SizedBox(height: g.espaceSousTitre),
                    Text(
                      capture.sousTitre,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      style: GoogleFonts.geist(
                        fontSize: g.tailleSousTitre,
                        height: 1.3,
                        fontWeight: FontWeight.w500,
                        color: accent,
                      ),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: (toile.width - g.largeurTelephone) / 2,
                bottom: g.basTelephone,
                child: _Cadre(g: g, capture: capture),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Le téléphone : bord encre, écran arrondi, app mise à l'échelle.
class _Cadre extends StatelessWidget {
  const _Cadre({required this.g, required this.capture, this.ombre = true});
  final Gabarit g;
  final Capture capture;
  final bool ombre;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(g.bord),
      decoration: BoxDecoration(
        color: encre,
        borderRadius: BorderRadius.circular(g.rayonEcran + g.bord),
        boxShadow: ombre
            ? const [
                BoxShadow(color: Color(0x1F111113), blurRadius: 40, offset: Offset(0, 18)),
                BoxShadow(color: Color(0x0F111113), blurRadius: 8, offset: Offset(0, 2)),
              ]
            : null,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(g.rayonEcran),
        child: SizedBox(
          width: g.ecran.width * g.echelle,
          height: g.ecran.height * g.echelle,
          child: FittedBox(
            fit: BoxFit.fill,
            child: SizedBox.fromSize(size: g.ecran, child: _Telephone(g: g, capture: capture)),
          ),
        ),
      ),
    );
  }
}

/// L'app elle-même, dans le MediaQuery du téléphone simulé (taille,
/// encarts système), avec sa propre MaterialApp : les routes poussées sur
/// le navigateur racine (sheet du +) restent dans l'écran du téléphone.
class _Telephone extends StatelessWidget {
  const _Telephone({required this.g, required this.capture});
  final Gabarit g;
  final Capture capture;

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context).copyWith(
      size: g.ecran,
      devicePixelRatio: 3,
      padding: g.encarts,
      viewPadding: g.encarts,
      textScaler: TextScaler.noScaling,
    );
    return MediaQuery(
      data: media,
      child: Stack(
        children: [
          ProviderScope(
            overrides: [if (capture.onglet != null) ongletProvider.overrideWith((ref) => capture.onglet!)],
            child: MaterialApp(
              theme: AppTheme.clair,
              debugShowCheckedModeBanner: false,
              locale: Locale(langue),
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: capture.ecran(),
            ),
          ),
          if (android) ...[
            Positioned(left: 0, right: 0, top: 0, height: g.encarts.top, child: const IgnorePointer(child: _BarreEtatAndroid())),
            Positioned(left: 0, right: 0, bottom: 0, height: g.encarts.bottom, child: const IgnorePointer(child: _BarreGestes())),
          ] else
            Positioned(left: 0, right: 0, top: 0, height: g.encarts.top, child: const IgnorePointer(child: _BarreEtat())),
        ],
      ),
    );
  }
}

class _BarreEtat extends StatelessWidget {
  const _BarreEtat();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          left: 0,
          width: 130,
          top: 15,
          child: Text(
            '9:41',
            textAlign: TextAlign.center,
            style: GoogleFonts.geist(fontSize: 16.5, fontWeight: FontWeight.w600, color: encre, letterSpacing: -0.2),
          ),
        ),
        // Dynamic Island.
        Positioned(
          top: 11,
          left: (390 - 124) / 2,
          child: Container(
            width: 124,
            height: 36,
            decoration: BoxDecoration(color: Colors.black, borderRadius: BorderRadius.circular(18)),
          ),
        ),
        Positioned(
          right: 0,
          width: 130,
          top: 19,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              _Reseau(),
              SizedBox(width: 6),
              _Wifi(),
              SizedBox(width: 6),
              _Batterie(),
            ],
          ),
        ),
      ],
    );
  }
}

/// Barre d'état Android générique : heure à gauche, caméra perforée au
/// centre, réseau, Wi-Fi et batterie à droite.
class _BarreEtatAndroid extends StatelessWidget {
  const _BarreEtatAndroid();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          left: 22,
          top: 10,
          child: Text(
            '9:41',
            style: GoogleFonts.geist(fontSize: 14, fontWeight: FontWeight.w500, color: encre),
          ),
        ),
        Positioned(
          top: 9,
          left: (412 - 18) / 2,
          child: Container(
            width: 18,
            height: 18,
            decoration: const BoxDecoration(color: Colors.black, shape: BoxShape.circle),
          ),
        ),
        Positioned(
          right: 20,
          top: 12,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const _Wifi(),
              const SizedBox(width: 5),
              CustomPaint(size: const Size(13, 13), painter: _ReseauAndroidPeintre()),
              const SizedBox(width: 5),
              Container(
                width: 8,
                height: 14,
                decoration: BoxDecoration(color: encre, borderRadius: BorderRadius.circular(2)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ReseauAndroidPeintre extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(size.width, 0)
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close(),
      Paint()..color = encre,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Barre de navigation gestuelle Android : un petit trait centré.
class _BarreGestes extends StatelessWidget {
  const _BarreGestes();

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: const Alignment(0, 0.2),
      child: Container(
        width: 108,
        height: 4,
        decoration: BoxDecoration(color: encre.withValues(alpha: 0.85), borderRadius: BorderRadius.circular(2)),
      ),
    );
  }
}

/// Feature graphic Google Play (512×250 points × 2 = 1024×500) : icône,
/// nom, accroche à gauche ; téléphone Android avec l'Accueil à droite.
class _FeatureGraphic extends StatelessWidget {
  const _FeatureGraphic({required this.icone});
  final List<int> icone;

  @override
  Widget build(BuildContext context) {
    const g = Gabarit(
      toile: Size(512, 250),
      ratio: 2,
      ecran: Size(412, 892),
      encarts: EdgeInsets.only(top: 36, bottom: 24),
      bord: 5,
      largeurTelephone: 168,
      rayonEcran: 16,
      basTelephone: 0,
      hautTitre: 0,
      tailleTitre: 0,
      tailleSousTitre: 0,
      espaceSousTitre: 0,
    );
    return Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: fond,
        child: SizedBox(
          width: 512,
          height: 250,
          child: Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              Positioned(
                left: 44,
                top: 0,
                bottom: 0,
                width: 250,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(13),
                      child: Image.memory(Uint8List.fromList(icone), width: 56, height: 56, filterQuality: FilterQuality.high),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Koudi Na',
                      style: GoogleFonts.geist(fontSize: 38, height: 1.05, fontWeight: FontWeight.w700, letterSpacing: -1.2, color: encre),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      fr ? 'Ton argent, en clair' : 'Your money, made clear',
                      style: GoogleFonts.geist(fontSize: 19, height: 1.2, fontWeight: FontWeight.w500, color: accent, letterSpacing: -0.2),
                    ),
                  ],
                ),
              ),
              Positioned(
                right: 44,
                top: 30,
                child: _Cadre(
                  g: g,
                  ombre: false,
                  capture: Capture('feature', '', '', () => const AppShell(), onglet: 0),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Reseau extends StatelessWidget {
  const _Reseau();
  @override
  Widget build(BuildContext context) => Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final h in [4.0, 6.5, 9.0, 11.5])
            Container(
              width: 3,
              height: h,
              margin: const EdgeInsets.only(right: 1.5),
              decoration: BoxDecoration(color: encre, borderRadius: BorderRadius.circular(1)),
            ),
        ],
      );
}

class _Wifi extends StatelessWidget {
  const _Wifi();
  @override
  Widget build(BuildContext context) => CustomPaint(size: const Size(16, 12), painter: _WifiPeintre());
}

class _WifiPeintre extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final centre = Offset(size.width / 2, size.height);
    final pinceau = Paint()..color = encre;
    for (final (r, debut) in [(12.0, 0.0), (8.0, 0.0), (4.0, 0.0)]) {
      final rect = Rect.fromCircle(center: centre, radius: r);
      final chemin = Path()
        ..moveTo(centre.dx, centre.dy)
        ..arcTo(rect, -2.36 + debut, 1.57, false)
        ..close();
      canvas.drawPath(chemin, pinceau);
      canvas.drawPath(
        Path()
          ..moveTo(centre.dx, centre.dy)
          ..arcTo(Rect.fromCircle(center: centre, radius: r - 2.2), -2.36, 1.57, false)
          ..close(),
        Paint()
          ..color = fond
          ..blendMode = BlendMode.src,
      );
      if (r == 4.0) canvas.drawPath(chemin, pinceau);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _Batterie extends StatelessWidget {
  const _Batterie();
  @override
  Widget build(BuildContext context) => Row(
        children: [
          Container(
            width: 25,
            height: 12,
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              border: Border.all(color: encre.withValues(alpha: 0.4), width: 1),
              borderRadius: BorderRadius.circular(3.5),
            ),
            child: Container(
              decoration: BoxDecoration(color: encre, borderRadius: BorderRadius.circular(1.5)),
            ),
          ),
          Container(
            width: 1.5,
            height: 4,
            margin: const EdgeInsets.only(left: 1),
            decoration: BoxDecoration(color: encre.withValues(alpha: 0.4), borderRadius: BorderRadius.circular(1)),
          ),
        ],
      );
}

/// Un mois réaliste (le mois courant, jusqu'à aujourd'hui) et cinq mois
/// d'historique. FR : FCFA à Niamey. EN : dollars, montants à l'échelle.
Future<void> _donneesDemo() async {
  final repo = TransactionRepository();
  final now = DateTime.now();
  var n = 0;
  DateTime j(int jour, [int moisDecale = 0, int heure = 12]) {
    final dernier = DateTime(now.year, now.month - moisDecale + 1, 0).day;
    final d = DateTime(now.year, now.month - moisDecale, jour.clamp(1, dernier), heure);
    return moisDecale == 0 && d.isAfter(now) ? now.subtract(const Duration(minutes: 30)) : d;
  }

  // m : montant FCFA ; usd : montant en dollars.
  Future<void> t(DateTime d, int m, int usd, String cat, String compte, String noteFr, String noteEn, {bool entree = false}) =>
      repo.enregistrer(
        Transaction(
          id: 'demo${n++}',
          date: d,
          type: entree ? TypeMouvement.entree : TypeMouvement.depense,
          montant: fr ? m : usd,
          categorieId: cat,
          compteId: compte,
          note: fr ? noteFr : noteEn,
        ),
      );

  // Historique : cinq mois précédents (Analyse 6 mois / année).
  for (final (m, dep) in [(5, 0.86), (4, 0.94), (3, 0.81), (2, 0.97), (1, 0.89)]) {
    await t(j(1, m), 350000, 4200, 'cat-salaire', 'compte-banque', 'Salaire', 'Salary', entree: true);
    await t(j(1, m), 80000, 800, 'cat-epargne', 'compte-epargne', 'Virement au coffre', 'Transfer to vault');
    await t(j(2, m), 50000, 750, 'cat-loyer-charges', 'compte-banque', 'Loyer', 'Rent');
    await t(j(9, m), (70000 * dep).round(), (520 * dep).round(), 'cat-nourriture', 'compte-especes', 'Courses du mois', 'Groceries');
    await t(j(15, m), (25000 * dep).round(), (180 * dep).round(), 'cat-transport', 'compte-especes', 'Carburant', 'Fuel');
    await t(j(20, m), 40000, 300, 'cat-soutien-familial', 'compte-mobile-money', 'Envoi à maman', 'Sent to mom');
    await t(j(24, m), (20000 * dep).round(), (160 * dep).round(), 'cat-divers', 'compte-especes', 'Divers', 'Misc');
  }

  // Mois courant : les jours sont répartis entre le 1er et avant-hier, et
  // les grosses dépenses dosées pour rester un peu sous le rythme du mois.
  // Le rendu reste donc crédible quel que soit le jour où on le lance.
  final joursDuMois = DateTime(now.year, now.month + 1, 0).day;
  int jour(int surTrente) => (surTrente * (now.day - 2) / 30).round().clamp(1, now.day);
  final (entrees, petites, grosses) = fr ? (445000, 52000, 255000) : (5000, 424, 3090);
  final dose = ((now.day / joursDuMois * 0.96 * entrees - petites) / grosses).clamp(0.2, 1.0);
  int fcfa(int montant) => (montant * dose / 1000).round() * 1000;
  int usd(int montant) => (montant * dose / 5).round() * 5;
  final vendredi = now.subtract(Duration(days: (now.weekday - DateTime.friday) % 7));
  final vendredis = [vendredi, vendredi.subtract(const Duration(days: 7))];

  await t(j(1), 350000, 4200, 'cat-salaire', 'compte-banque', 'Salaire', 'Salary', entree: true);
  await t(j(1), fcfa(115000), usd(1400), 'cat-epargne', 'compte-epargne', 'Virement au coffre', 'Transfer to vault');
  await t(j(jour(3)), fcfa(50000), usd(750), 'cat-loyer-charges', 'compte-banque', 'Loyer', 'Rent');
  await t(j(jour(5)), 9500, 95, 'cat-loyer-charges', 'compte-mobile-money', 'Facture NIGELEC', 'Electricity bill');
  await t(j(jour(7)), fcfa(25000), usd(200), 'cat-epargne', 'compte-mobile-money', 'Cotisation tontine', 'Savings club');
  await t(j(jour(9)), fcfa(25000), usd(240), 'cat-nourriture', 'compte-especes', 'Courses au marché', 'Groceries');
  await t(j(jour(13)), 75000, 650, 'cat-freelance', 'compte-mobile-money', 'Site web client', 'Website project', entree: true);
  await t(j(jour(16)), 7500, 45, 'cat-transport', 'compte-especes', 'Carburant moto', 'Fuel');
  await t(j(jour(18)), 3500, 25, 'cat-sante', 'compte-especes', 'Pharmacie', 'Pharmacy');
  await t(j(jour(21)), 5000, 18, 'cat-formation-livres', 'compte-banque', 'Livre', 'Book');
  await t(j(jour(24)), 1500, 6, 'cat-transport', 'compte-especes', 'Taxi', 'Bus fare');
  await t(j(jour(27)), fcfa(40000), usd(500), 'cat-soutien-familial', 'compte-mobile-money', 'Envoi à maman', 'Sent to mom');
  await t(j(jour(30)), 20000, 150, 'cat-don-recu', 'compte-especes', 'Cadeau de tonton', 'Birthday gift', entree: true);
  for (final d in vendredis.where((d) => d.month == now.month)) {
    await t(DateTime(d.year, d.month, d.day, 14), 2000, 20, 'cat-sadaqa-deen', 'compte-especes', 'Sadaqa du vendredi', 'Charity');
  }
  final hier = now.subtract(const Duration(days: 1));
  await t(DateTime(hier.year, hier.month, hier.day, 19), 12000, 135, 'cat-nourriture', 'compte-banque', 'Supermarché', 'Supermarket');
  await t(DateTime(hier.year, hier.month, hier.day, 8), 1000, 12, 'cat-transport', 'compte-especes', 'Taxi', 'Taxi');
  final ce = DateTime(now.year, now.month, now.day);
  await t(ce.add(const Duration(hours: 8)), 500, 4, 'cat-nourriture', 'compte-especes', 'Pain du matin', 'Breakfast');
  await t(ce.add(const Duration(hours: 10)), 5000, 30, 'cat-data-telecom', 'compte-mobile-money', 'Forfait internet', 'Phone plan');
  await t(ce.add(const Duration(hours: 13)), 2500, 14, 'cat-nourriture', 'compte-especes', 'Déjeuner', 'Lunch');
}
