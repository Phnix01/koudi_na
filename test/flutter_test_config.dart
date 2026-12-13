import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:koudi_na/core/theme/app_theme.dart';

/// Charge Geist avant les tests : sinon la police arrive au milieu du
/// premier test de widgets, et Flutter prend la mise à jour du texte
/// qui s'ensuit pour une animation jamais terminée.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;
  AppTheme.clair;
  await GoogleFonts.pendingFonts();
  await testMain();
}
