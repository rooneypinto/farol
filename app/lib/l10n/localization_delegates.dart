// Flutter 3.47+ deprecates these SDK-localization APIs in favour of the
// standalone material_ui/cupertino_ui packages, while the local validation
// SDK (3.44.x) predates that split. Keep one implementation for both lines.
// ignore_for_file: deprecated_member_use

import 'package:flutter/cupertino.dart' show CupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/material.dart';

/// Flutter ships Material/Widgets translations for pt, en, fr, es and de, but
/// not for Luxembourgish (lb). For lb we load the English framework strings
/// while the app's own copy comes from [FarolStrings].
class LbMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const LbMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'lb';

  @override
  Future<MaterialLocalizations> load(Locale locale) =>
      GlobalMaterialLocalizations.delegate.load(const Locale('en'));

  @override
  bool shouldReload(LocalizationsDelegate<MaterialLocalizations> old) => false;
}

class LbWidgetsLocalizationsDelegate
    extends LocalizationsDelegate<WidgetsLocalizations> {
  const LbWidgetsLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'lb';

  @override
  Future<WidgetsLocalizations> load(Locale locale) =>
      GlobalWidgetsLocalizations.delegate.load(const Locale('en'));

  @override
  bool shouldReload(LocalizationsDelegate<WidgetsLocalizations> old) => false;
}

class LbCupertinoLocalizationsDelegate
    extends LocalizationsDelegate<CupertinoLocalizations> {
  const LbCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'lb';

  @override
  Future<CupertinoLocalizations> load(Locale locale) =>
      GlobalCupertinoLocalizations.delegate.load(const Locale('en'));

  @override
  bool shouldReload(LocalizationsDelegate<CupertinoLocalizations> old) => false;
}

const List<LocalizationsDelegate<dynamic>> farolLocalizationsDelegates = [
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
  LbMaterialLocalizationsDelegate(),
  LbWidgetsLocalizationsDelegate(),
  LbCupertinoLocalizationsDelegate(),
];
