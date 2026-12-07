import 'package:greener/core/utils/p_device_type.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class Constants {
  //Primary Colors
  static const yellow1 = Color(0xffFF8800);
  static const yellowLogo = Color(0xffFF9C00);
  static const yellow = Color(0xffffb41b);
  static const yellowN2A = Color(0xffFFECCB);

  static const yellowN1 = Color(0xffFFCB6E);
  static const yellowN2 = Color(0xffFFE1AF);
  static const yellowN3 = Color(0xffFFFAED);
  static const chatColor = Color(0xffffe1af);

  //Grey Scales (from image order)
  // Base
  static const white = Color(0xFFFFFFFF);
  static const black = Color(0xFF000000);
  static const complementaryBlack = Color(0xFF1D093C);
  static const transparent = Color(0x00FFFFFF);
  static const dialogColor = Color(0xCCF2F2F2);

// Gray (light mode)
  static const gray25 = Color(0xFFFCFCFD);
  static const gray50 = Color(0xFFF9FAFB);
  static const gray100 = Color(0xFFF2F4F7);
  static const gray200 = Color(0xFFE4E7EC);
  static const gray300 = Color(0xFFD0D5DD);
  static const gray400 = Color(0xFF98A2B3);
  static const gray500 = Color(0xFF667085);
  static const gray600 = Color(0xFF475467);
  static const gray700 = Color(0xFF344054);
  static const gray800 = Color(0xFF182230);
  static const gray900 = Color(0xFF101828);
  static const gray950 = Color(0xFF0C111D);

// Brand
  static const oldBrand25 = Color(0xFFFBFAFF);
  static const oldBrand50 = Color(0xFFF6F2FF);
  static const oldBrand100 = Color(0xFFEFE7FF);
  static const oldBrand200 = Color(0xFFD2D2FF);
  static const oldBrand300 = Color(0xFFC9ADFF);
  static const oldBrand400 = Color(0xFFB07FFF);
  static const oldBrand500 = Color(0xFF994BFF);
  static const oldBrand600 = Color(0xFF9026FF);
  static const oldBrand700 = Color(0xFF7D12E5);
  static const oldBrand800 = Color(0xFF6C11C6);
  static const oldBrand900 = Color(0xFF5A10A2);
  static const oldBrand950 = Color(0xFF37076E);

  // Greener green, built around brand600 (the app's base colour #33A543).
  static const brand25 = Color(0xFFF6FCF7);
  static const brand50 = Color(0xFFEDF8EF);
  static const brand100 = Color(0xFFD9F0DC);
  static const brand200 = Color(0xFFB5E2BB);
  static const brand300 = Color(0xFF8BD195);
  static const brand400 = Color(0xFF5FBD6C);
  static const brand500 = Color(0xFF45B155);
  static const brand600 = Color(0xFF33A543);
  static const brand700 = Color(0xFF2A8A38);
  static const brand800 = Color(0xFF236F2E);
  static const brand900 = Color(0xFF1D5A26);
  static const brand950 = Color(0xFF0F3314);

  static const brandButtonBorderColor = Color(0x1FFFFFFF);

// Error
  static const error25 = Color(0xFFFFFAFA);
  static const error50 = Color(0xFFFEF3F2);
  static const error100 = Color(0xFFFEE4E2);
  static const error200 = Color(0xFFFECFCA);
  static const error300 = Color(0xFFFDA29B);
  static const error400 = Color(0xFFF97066);
  static const error500 = Color(0xFFF04438);
  static const error600 = Color(0xFFD92D20);
  static const error700 = Color(0xFFB42318);
  static const error800 = Color(0xFF912018);
  static const error900 = Color(0xFF7A271A);
  static const error950 = Color(0xFF55160C);

// Warning
  static const warning25 = Color(0xFFFFFCF5);
  static const warning50 = Color(0xFFFFFAEB);
  static const warning100 = Color(0xFFFEF0C7);
  static const warning200 = Color(0xFFFEDF89);
  static const warning300 = Color(0xFFFEC84B);
  static const warning400 = Color(0xFFFDB022);
  static const warning500 = Color(0xFFF79009);
  static const warning600 = Color(0xFFDC6803);
  static const warning700 = Color(0xFFB54708);
  static const warning800 = Color(0xFF93370D);
  static const warning900 = Color(0xFF7A2E0E);
  static const warning950 = Color(0xFF4E1D09);

// Success
  static const success25 = Color(0xFFF6FEF9);
  static const success50 = Color(0xFFECFDF3);
  static const success100 = Color(0xFFDCFAE6);
  static const success200 = Color(0xFFABEFCD);
  static const success300 = Color(0xFF75E0A7);
  static const success400 = Color(0xFF47CD89);
  static const success500 = Color(0xFF17B26A);
  static const success600 = Color(0xFF079455);
  static const success700 = Color(0xFF067647);
  static const success800 = Color(0xFF085D3A);
  static const success900 = Color(0xFF074D31);
  static const success950 = Color(0xFF053321);

// Extra colors (keep only if still in use elsewhere)
  static const greyN = Color(0xFFE2D9E9);
  static const greyN7 = Color(0xFFF5F5F5);
  static const greyN11 = Color(0xFFFCFAFA);
  static const greyN6 = Color(0xFFF6F6F6);
  static const greyN10 = Color(0xFF7D8C8D);
  static const greyTab = Color(0xFFE7E3EB);
  static const greyN9 = Color(0xFFECF0F1);
  static const greyBar = Color(0xFFEFEEF1);
  static final blueBGSheet = const Color(0xFF1D093C).withValues(alpha: 0.3);
  static const blueGrey = Color(0xFF37474F);
  //Sand Scales
  static const brownN = Color(0x80FFA121);

  static const sand1 = Color(0xffAB816E);
  static const sand = Color(0xffD6A08F);
  static const sandN1 = Color(0xffDEB1A7);
  static const sandN2 = Color(0xffE5C3BB);
  static const sandN3 = Color(0xffEFD7CF);
  static const sandN4 = Color(0xffF6E9E3);
  static const sandN5 = Color(0xffFBF7F5);
  //Complementary Colors
  static const pinkN1 = Color(0xffFFD8DA);

  static const red1 = Color(0xffC70015);
  static const red = Color(0xffFF3E45);
  static const redN = Color(0xFFD93D3D);
  static const redN1 = Color(0xffFFB9A4);
  static const redN3 = Color(0xffF57061);
  static const blue3 = Color(0xff34495E);
  static const blue4 = Color.fromARGB(255, 19, 85, 108);
  static const blue1 = Color(0xff073E8B);
  static const blue = Color(0xff0079D3);
  static const blueN1 = Color(0xff00ACFF);
  static const blueN2 = Color(0xff007AFF);
  static const blue2 = Color(0xffeceff1);
  static const blueSky = Color(0xffebf5ff);
  static const blueZoom = Color(0xff4A8CFF);
  static const teal1 = Color(0xff007F7A);
  static const teal = Color(0xff00D4D3);
  static const tealN1 = Color(0xffA4F3F3);

  static const green = Color(0xff00D847);
  static const green3 = Color(0xff26AD61);
  static const green1 = Color.fromARGB(225, 18, 164, 18);
  static const greenN2 = Color(0xffd3eae5);
  static const greenN3 = Color(0xFF26947D);

  static const successGreen = Color(0xff57BF5D);
  static const orange = Color(0xffFF8332);

  static const randomP5 = Color(0xffAD267A);
  static const randomP4 = Color(0xff4F6BD4);
  static const whiteBackground = Color(0xfff5f5f5);
  static const addCommentBackground = Color(0x66E6E6E9);
  static const secondary500 = Color(0xffFFA00A);
  static const secondary600 = Color(0xffFF8800);
  static const secondary800 = Color(0xffA14D0B);
  static const secondary950 = Color(0xff592D08);
  static const secondary25 = Color(0xffFFFDF7);
  static const secondary50 = Color(0xFFFFFBEC);
  static const secondary100 = Color(0xffFFF5D3);
  static const secondary200 = Color(0xFFFFE8A5);

  static const Color darkViolet = Color.fromRGBO(61, 6, 113, 1);
  static double getFixedHorizontalPadding(BuildContext context) {
    return PDeviceType.isTablet(context) ? 20.0.w : 16.0.w;
  }

  static double getFixedLeadingIconHorizontalPadding(BuildContext context) {
    return PDeviceType.isTablet(context) ? 26.0.w : 20.0.w;
  }

  static double getLoginHorizontalPadding(BuildContext context) {
    return MediaQuery.of(context).size.width * 0.236;
  }

  static double getTabletHorizontalPadding(BuildContext context) {
    return 64.w;
  }

  // Sand
  static const sand25 = Color(0xFFFAF9F7);
  static const sand50 = Color(0xFFF5EFE6);
  static const sand100 = Color(0xFFEDE6DD);
  static const sand200 = Color(0xFFDCCFC3);
  static const sand300 = Color(0xFFBFA094);
  static const sand400 = Color(0xFFA18072);
  static const sand500 = Color(0xFF846358);
  static const sand600 = Color(0xFF6F5043);
  static const sand700 = Color(0xFF553B2B);
  static const sand800 = Color(0xFF43291B);
  static const sand900 = Color(0xFF2C1608);
  static const sand950 = Color(0xFF1A0C02);

  // Green Light
  static const greenLight25 = Color(0xFFF6FEF9);
  static const greenLight50 = Color(0xFFF0FDF4);
  static const greenLight100 = Color(0xFFDCFCE7);
  static const greenLight200 = Color(0xFFBBF7D0);
  static const greenLight300 = Color(0xFF86EFAC);
  static const greenLight400 = Color(0xFF4ADE80);
  static const greenLight500 = Color(0xFF22C55E);
  static const greenLight600 = Color(0xFF16A34A);
  static const greenLight700 = Color(0xFF15803D);
  static const greenLight800 = Color(0xFF166534);
  static const greenLight900 = Color(0xFF14532D);
  static const greenLight950 = Color(0xFF052E16);

  // Green
  static const green25 = Color(0xFFF6FEF9);
  static const green50 = Color(0xFFF0FDF4);
  static const green100 = Color(0xFFDCFCE7);
  static const green200 = Color(0xFFBBF7D0);
  static const green300 = Color(0xFF86EFAC);
  static const green400 = Color(0xFF4ADE80);
  static const green500 = Color(0xFF22C55E);
  static const green600 = Color(0xFF16A34A);
  static const green700 = Color(0xFF15803D);
  static const green800 = Color(0xFF166534);
  static const green900 = Color(0xFF14532D);
  static const green950 = Color(0xFF052E16);

  // Teal
  static const teal25 = Color(0xFFF6FEFC);
  static const teal50 = Color(0xFFF0FDF9);
  static const teal100 = Color(0xFFCCFBF1);
  static const teal200 = Color(0xFF99F6E4);
  static const teal300 = Color(0xFF5EEAD4);
  static const teal400 = Color(0xFF2DD4BF);
  static const teal500 = Color(0xFF14B8A6);
  static const teal600 = Color(0xFF0D9488);
  static const teal700 = Color(0xFF0F766E);
  static const teal800 = Color(0xFF115E59);
  static const teal900 = Color(0xFF134E4A);
  static const teal950 = Color(0xFF042F2E);

  // Cyan
  static const cyan25 = Color(0xFFF5FEFF);
  static const cyan50 = Color(0xFFECFEFF);
  static const cyan100 = Color(0xFFCFFAFE);
  static const cyan200 = Color(0xFFA5F3FC);
  static const cyan300 = Color(0xFF67E8F9);
  static const cyan400 = Color(0xFF22D3EE);
  static const cyan500 = Color(0xFF06B6D4);
  static const cyan600 = Color(0xFF0891B2);
  static const cyan700 = Color(0xFF0E7490);
  static const cyan800 = Color(0xFF155E75);
  static const cyan900 = Color(0xFF164E63);
  static const cyan950 = Color(0xFF083344);

  // Blue Light
  static const blueLight25 = Color(0xFFF5FAFF);
  static const blueLight50 = Color(0xFFEFF8FF);
  static const blueLight100 = Color(0xFFD1E9FF);
  static const blueLight200 = Color(0xFFB2DDFF);
  static const blueLight300 = Color(0xFF84CAFF);
  static const blueLight400 = Color(0xFF53B1FD);
  static const blueLight500 = Color(0xFF2E90FA);
  static const blueLight600 = Color(0xFF1570EF);
  static const blueLight700 = Color(0xFF175CD3);
  static const blueLight800 = Color(0xFF1849A9);
  static const blueLight900 = Color(0xFF194185);
  static const blueLight950 = Color(0xFF102A56);

  // Blue
  static const blue25 = Color(0xFFF5FAFF);
  static const blue50 = Color(0xFFEFF6FF);
  static const blue100 = Color(0xFFDBEAFE);
  static const blue200 = Color(0xFFB2DDFF);
  static const blue300 = Color(0xFF93C5FD);
  static const blue400 = Color(0xFF60A5FA);
  static const blue500 = Color(0xFF3B82F6);
  static const blue600 = Color(0xFF2563EB);
  static const blue700 = Color(0xFF1D4ED8);
  static const blue800 = Color(0xFF1E40AF);
  static const blue900 = Color(0xFF1E3A8A);
  static const blue950 = Color(0xFF172554);

  // Blue Dark
  static const blueDark25 = Color(0xFFF5F8FF);
  static const blueDark50 = Color(0xFFEFF4FF);
  static const blueDark100 = Color(0xFFD1E0FF);
  static const blueDark200 = Color(0xFFB2CCFF);
  static const blueDark300 = Color(0xFF84ADFF);
  static const blueDark400 = Color(0xFF528BFF);
  static const blueDark500 = Color(0xFF2970FF);
  static const blueDark600 = Color(0xFF155EEF);
  static const blueDark700 = Color(0xFF004EEB);
  static const blueDark800 = Color(0xFF0239A3);
  static const blueDark900 = Color(0xFF022B7A);
  static const blueDark950 = Color(0xFF001845);

  // Indigo
  static const indigo25 = Color(0xFFF5F8FF);
  static const indigo50 = Color(0xFFEEF4FF);
  static const indigo100 = Color(0xFFE0EAFF);
  static const indigo200 = Color(0xFFC7D7FE);
  static const indigo300 = Color(0xFFA4BCFD);
  static const indigo400 = Color(0xFF8098F9);
  static const indigo500 = Color(0xFF6172F3);
  static const indigo600 = Color(0xFF444CE7);
  static const indigo700 = Color(0xFF3538CD);
  static const indigo800 = Color(0xFF2D31A6);
  static const indigo900 = Color(0xFF2D3282);
  static const indigo950 = Color(0xFF1E1B4B);

  // Purple
  static const purple25 = Color(0xFFFAF8FF);
  static const purple50 = Color(0xFFF4F3FF);
  static const purple100 = Color(0xFFE9D7FE);
  static const purple200 = Color(0xFFD6BBFB);
  static const purple300 = Color(0xFFB692F6);
  static const purple400 = Color(0xFF9E77ED);
  static const purple500 = Color(0xFF7F56D9);
  static const purple600 = Color(0xFF6941C6);
  static const purple700 = Color(0xFF53389E);
  static const purple800 = Color(0xFF42307D);
  static const purple900 = Color(0xFF2C1A4A);
  static const purple950 = Color(0xFF1A1132);

  // Fuchsia
  static const fuchsia25 = Color(0xFFFEF6FB);
  static const fuchsia50 = Color(0xFFFDF2FA);
  static const fuchsia100 = Color(0xFFFCE7F6);
  static const fuchsia200 = Color(0xFFFBC4ED);
  static const fuchsia300 = Color(0xFFF387C5);
  static const fuchsia400 = Color(0xFFE74694);
  static const fuchsia500 = Color(0xFFC01048);
  static const fuchsia600 = Color(0xFFA11043);
  static const fuchsia700 = Color(0xFF89123E);
  static const fuchsia800 = Color(0xFF6F0C2F);
  static const fuchsia900 = Color(0xFF4E0622);
  static const fuchsia950 = Color(0xFF2A0213);

  // Pink
  static const pink25 = Color(0xFFFFF5F6);
  static const pink50 = Color(0xFFFFE4E8);
  static const pink100 = Color(0xFFFECDD6);
  static const pink200 = Color(0xFFFDA4AF);
  static const pink300 = Color(0xFFFB7185);
  static const pink400 = Color(0xFFF43F5E);
  static const pink500 = Color(0xFFE11D48);
  static const pink600 = Color(0xFFBE123C);
  static const pink700 = Color(0xFF9F1239);
  static const pink800 = Color(0xFF881337);
  static const pink900 = Color(0xFF4C0519);
  static const pink950 = Color(0xFF2A0213);

  // Rose
  static const rose25 = Color(0xFFFFF5F6);
  static const rose50 = Color(0xFFFFE4E6);
  static const rose100 = Color(0xFFFECDD3);
  static const rose200 = Color(0xFFFDA4AF);
  static const rose300 = Color(0xFFFB7185);
  static const rose400 = Color(0xFFF43F5E);
  static const rose500 = Color(0xFFE11D48);
  static const rose600 = Color(0xFFBE123C);
  static const rose700 = Color(0xFF9F1239);
  static const rose800 = Color(0xFF881337);
  static const rose900 = Color(0xFF4C0519);
  static const rose950 = Color(0xFF2A0213);

  // Orange
  static const orange25 = Color(0xFFFFFAF5);
  static const orange50 = Color(0xFFFFF4E5);
  static const orange100 = Color(0xFFFFE6C7);
  static const orange200 = Color(0xFFFFD6A0);
  static const orange300 = Color(0xFFFFB877);
  static const orange400 = Color(0xFFFF9C3A);
  static const orange500 = Color(0xFFFD7E14);
  static const orange600 = Color(0xFFEA580C);
  static const orange700 = Color(0xFFB54708);
  static const orange800 = Color(0xFF93370D);
  static const orange900 = Color(0xFF7A2E0E);
  static const orange950 = Color(0xFF431407);

  // Base Colors
  static const baseWhite = Color(0xFFFFFFFF);
  static const baseBlack = Color(0xFF000000);
  static const baseTransparent = Color(0x00FFFFFF);

  // Shadows
  static const shadowXS = [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      color: Color(0x0D101828),
      spreadRadius: 0,
    ),
  ];

  static const shadowDropdown = [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 6,
      spreadRadius: -2,
      color: Color(0x08101828),
    ),
    BoxShadow(
      offset: Offset(0, 12),
      blurRadius: 16,
      spreadRadius: -4,
      color: Color(0x14101828),
    ),
  ];

  static const List<BoxShadow> shadowOverflow = [
    BoxShadow(
      color: Color(0x1018280D),
      offset: Offset(0, -2),
      blurRadius: 4,
      spreadRadius: 0,
    ),
  ];

  // New shadow constants for buttons
  static const List<BoxShadow> shadowXsSkeuomorphic = [
    BoxShadow(
      offset: Offset(0, 1),
      blurRadius: 2,
      color: Color(0x0D101828),
    ),
    BoxShadow(
      offset: Offset(0, -2),
      blurRadius: 0,
      color: Color(0x0D101828),
      spreadRadius: 0,
    ),
    BoxShadow(
      offset: Offset(0, 0),
      blurRadius: 0,
      color: Color(0x2E101828),
      spreadRadius: 1,
    ),
    BoxShadow(
      offset: Offset(0, 2),
      blurRadius: 0,
      color: Color(0x1AFFFFFF),
      spreadRadius: 0,
    ),
  ];

  static const List<BoxShadow> shadowLg = [
    BoxShadow(
      offset: Offset(0, 4),
      blurRadius: 6,
      color: Color(0x0D101828),
    ),
    BoxShadow(
      offset: Offset(0, 10),
      blurRadius: 15,
      spreadRadius: -3,
      color: Color(0x1A101828),
    ),
  ];

  static const List<BoxShadow> shadowSidePane = [
    BoxShadow(
      offset: Offset(10, 0),
      blurRadius: 8,
      color: Color(0x14101828),
      blurStyle: BlurStyle.outer,
    ),
  ];

  // Gray
}

enum PStyle { primary, secondary, tertiary, link, secondaryError }

enum PButtonSizeStyle {
  caption,
  button2XL,
  buttonXL,
  buttonLG,
  buttonMD,
  buttonSM,
  buttonXS,
}

enum PDropdownSizeStyle {
  dropdownMD,
  dropdownSM,
  dropdownXS,
}

enum PSize {
  // Display sizes for large headings
  displayXL,
  displayLG,
  displayMD,
  displaySM,
  displayXS,
  // Text sizes for body text
  textXL,
  textLG,
  textMD,
  textSM,
  textXS,
  // Legacy sizes for backward compatibility
  veryLarge,
  large,
  medium,
  small,
  caption,
  title,
  semiLarge,
  xSmall,
  custom
}

class PTextStyle {
  final double fontSize;
  final double lineHeight;

  const PTextStyle(this.fontSize, this.lineHeight);
}

PSize getButtonTextSize(PButtonSizeStyle buttonStyle) {
  switch (buttonStyle) {
    case PButtonSizeStyle.button2XL:
      return PSize.textLG;
    case PButtonSizeStyle.buttonXL:
    case PButtonSizeStyle.buttonLG:
      return PSize.textMD;
    default:
      return PSize.textSM;
  }
}

EdgeInsets getButtonPadding(PButtonSizeStyle buttonStyle) {
  switch (buttonStyle) {
    case PButtonSizeStyle.caption:
      return EdgeInsets.symmetric(vertical: 4, horizontal: 10);
    case PButtonSizeStyle.buttonXS:
      return EdgeInsets.symmetric(vertical: 6, horizontal: 8);
    case PButtonSizeStyle.buttonSM:
      return EdgeInsets.symmetric(vertical: 8, horizontal: 12);
    case PButtonSizeStyle.buttonMD:
      return EdgeInsets.symmetric(vertical: 12, horizontal: 14);
    case PButtonSizeStyle.buttonLG:
      return EdgeInsets.symmetric(vertical: 10, horizontal: 16);
    case PButtonSizeStyle.buttonXL:
      return EdgeInsets.symmetric(vertical: 12, horizontal: 18);
    case PButtonSizeStyle.button2XL:
      return EdgeInsets.symmetric(vertical: 14, horizontal: 22);
  }
}

EdgeInsets getFieldPadding(PDropdownSizeStyle dropdownStyle) {
  switch (dropdownStyle) {
    case PDropdownSizeStyle.dropdownXS:
      return EdgeInsets.symmetric(vertical: 8.h, horizontal: 10.w);
    case PDropdownSizeStyle.dropdownSM:
      return EdgeInsets.symmetric(vertical: 8.h, horizontal: 12.w);
    case PDropdownSizeStyle.dropdownMD:
      return EdgeInsets.symmetric(vertical: 10.h, horizontal: 12.w);
  }
}

PSize getFieldText(PDropdownSizeStyle dropdownStyle) {
  switch (dropdownStyle) {
    case PDropdownSizeStyle.dropdownXS:
      return PSize.textSM;
    case PDropdownSizeStyle.dropdownSM:
    case PDropdownSizeStyle.dropdownMD:
      return PSize.textMD;
  }
}

double getCircularButtonIconSize(PButtonSizeStyle buttonStyle) {
  switch (buttonStyle) {
    case PButtonSizeStyle.caption:
      return 16.w;
    case PButtonSizeStyle.buttonXS:
    case PButtonSizeStyle.buttonSM:
    case PButtonSizeStyle.buttonMD:
    case PButtonSizeStyle.buttonLG:
    case PButtonSizeStyle.buttonXL:
      return 20.w;
    case PButtonSizeStyle.button2XL:
      return 24.w;
  }
}

EdgeInsets getCircularButtonPadding(PButtonSizeStyle buttonStyle) {
  switch (buttonStyle) {
    case PButtonSizeStyle.caption:
      return EdgeInsets.all(4.r);
    case PButtonSizeStyle.buttonXS:
      return EdgeInsets.all(6.r);
    case PButtonSizeStyle.buttonSM:
      return EdgeInsets.all(8.r);
    case PButtonSizeStyle.buttonMD:
      return EdgeInsets.all(10.r);
    case PButtonSizeStyle.buttonLG:
      return EdgeInsets.all(12.r);
    case PButtonSizeStyle.buttonXL:
      return EdgeInsets.all(14.r);
    case PButtonSizeStyle.button2XL:
      return EdgeInsets.all(16.r);
  }
}

// Returns a recommended diameter for circular buttons per size
double getCircularButtonDiameter(PButtonSizeStyle buttonStyle) {
  switch (buttonStyle) {
    case PButtonSizeStyle.caption:
      return 24;
    case PButtonSizeStyle.buttonXS:
      return 28;
    case PButtonSizeStyle.buttonSM:
      return 32;
    case PButtonSizeStyle.buttonMD:
      return 36;
    case PButtonSizeStyle.buttonLG:
      return 40;
    case PButtonSizeStyle.buttonXL:
      return 48;
    case PButtonSizeStyle.button2XL:
      return 56;
  }
}

PTextStyle getTextStyle(PSize pSize) {
  switch (pSize) {
    // Display sizes
    case PSize.displayXL:
      return const PTextStyle(60, 72);
    case PSize.displayLG:
      return const PTextStyle(48, 60);
    case PSize.displayMD:
      return const PTextStyle(36, 44);
    case PSize.displaySM:
      return const PTextStyle(30, 38);
    case PSize.displayXS:
      return const PTextStyle(24, 32);

    // Text sizes
    case PSize.textXL:
      return const PTextStyle(20, 30);
    case PSize.textLG:
      return const PTextStyle(18, 28);
    case PSize.textMD:
      return const PTextStyle(16, 24);
    case PSize.textSM:
      return const PTextStyle(14, 20);
    case PSize.textXS:
      return const PTextStyle(12, 18);

    // Legacy sizes for backward compatibility
    case PSize.veryLarge:
      return const PTextStyle(20, 30);
    case PSize.large:
      return const PTextStyle(18, 28);
    case PSize.medium:
      return const PTextStyle(16, 24);
    case PSize.small:
      return const PTextStyle(14, 20);
    case PSize.caption:
      return const PTextStyle(12, 18);
    case PSize.xSmall:
      return const PTextStyle(10, 16);
    case PSize.title:
      return const PTextStyle(30, 38);
    case PSize.semiLarge:
      return const PTextStyle(16, 24);
    case PSize.custom:
      return const PTextStyle(16, 24);
  }
}

// Legacy function for backward compatibility
double getFontSize(PSize pSize) {
  return getTextStyle(pSize).fontSize;
}
