import 'package:flutter/widgets.dart';

/// Icônes Phosphor (phosphoricons.com, licence MIT) réellement utilisées
/// par l'app, avec leurs polices dans `assets/fonts/phosphor/`.
///
/// Remplace le paquet `phosphor_flutter` : sa dernière version (2.1.0, mai
/// 2024) étend `IconData`, devenue `final`, et ne compile plus avec
/// Flutter 3.50. Les noms sont ceux du paquet. Pour ajouter une icône :
/// reprendre son point de code dans la police (phosphoricons.com).
typedef PhosphorIconData = IconData;

/// Simple alias de [Icon], gardé pour ne pas toucher aux écrans.
class PhosphorIcon extends Icon {
  const PhosphorIcon(
    super.icon, {
    super.key,
    super.size,
    super.color,
    super.semanticLabel,
  });
}

abstract final class PhosphorIconsRegular {
  static const _famille = 'PhosphorRegular';

  static const arrowSquareOut = IconData(
    0xe5de,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const arrowUpRight = IconData(
    0xe092,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const backspace = IconData(
    0xe0ae,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const bank = IconData(
    0xe0b4,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const bell = IconData(
    0xe0ce,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const bookOpen = IconData(
    0xe0e6,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const bowlFood = IconData(
    0xeaa4,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const calendarBlank = IconData(
    0xe10a,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const calendarCheck = IconData(
    0xe712,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const car = IconData(
    0xe112,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const caretDown = IconData(
    0xe136,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const caretLeft = IconData(
    0xe138,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const caretRight = IconData(
    0xe13a,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const chartBar = IconData(
    0xe150,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const coins = IconData(
    0xe78e,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const compass = IconData(
    0xe1c8,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const currencyCircleDollar = IconData(
    0xe54c,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const deviceMobile = IconData(
    0xe1e0,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const dotsThree = IconData(
    0xe1fe,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const dotsThreeOutline = IconData(
    0xe204,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const envelopeSimple = IconData(
    0xe218,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const eyeSlash = IconData(
    0xe224,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const fileText = IconData(
    0xe23a,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const flame = IconData(
    0xe624,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const gift = IconData(
    0xe276,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const handshake = IconData(
    0xe582,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const heart = IconData(
    0xe2a8,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const heartbeat = IconData(
    0xe2ac,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const house = IconData(
    0xe2c2,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const laptop = IconData(
    0xe586,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const lightbulb = IconData(
    0xe2dc,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const listBullets = IconData(
    0xe2f2,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const lockKey = IconData(
    0xe2fe,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const magnifyingGlass = IconData(
    0xe30c,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const moon = IconData(
    0xe330,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const mosque = IconData(
    0xecee,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const pencilSimple = IconData(
    0xe3b4,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const piggyBank = IconData(
    0xea04,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const plusCircle = IconData(
    0xe3d6,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const receipt = IconData(
    0xe3ec,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const repeat = IconData(
    0xe3f6,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const rocketLaunch = IconData(
    0xe3fe,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const shieldCheck = IconData(
    0xe40c,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const slidersHorizontal = IconData(
    0xe434,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const sparkle = IconData(
    0xe6a2,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const squaresFour = IconData(
    0xe464,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const storefront = IconData(
    0xe470,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const tShirt = IconData(
    0xe670,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const trash = IconData(
    0xe4a6,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const trendUp = IconData(
    0xe4ae,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const trophy = IconData(
    0xe67e,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const uploadSimple = IconData(
    0xe4c0,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const users = IconData(
    0xe4d6,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const usersThree = IconData(
    0xe68e,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const vault = IconData(
    0xe76e,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const wallet = IconData(
    0xe68a,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const wifiHigh = IconData(
    0xe4ea,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const x = IconData(
    0xe4f6,
    fontFamily: _famille,
    matchTextDirection: true,
  );
}

abstract final class PhosphorIconsBold {
  static const _famille = 'PhosphorBold';

  static const check = IconData(
    0xe182,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const minus = IconData(
    0xe32a,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const plus = IconData(
    0xe3d4,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const trendUp = IconData(
    0xe4ae,
    fontFamily: _famille,
    matchTextDirection: true,
  );
}

abstract final class PhosphorIconsFill {
  static const _famille = 'PhosphorFill';

  static const flame = IconData(
    0xe624,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const lockSimple = IconData(
    0xe308,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const question = IconData(
    0xe3e8,
    fontFamily: _famille,
    matchTextDirection: true,
  );

  static const trophy = IconData(
    0xe67e,
    fontFamily: _famille,
    matchTextDirection: true,
  );
}
