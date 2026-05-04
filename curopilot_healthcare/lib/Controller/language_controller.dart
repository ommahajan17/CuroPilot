import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import '../Localization/app_translations.dart';

class LanguageController extends GetxController {
  static const _storageKey = 'curopilot_locale';
  static const _hasSelectedStorageKey = 'curopilot_language_selected';

  final GetStorage _box = GetStorage();
  final selectedLocale = AppTranslations.fallbackLocale.obs;
  final hasSelectedLanguage = false.obs;

  @override
  void onInit() {
    super.onInit();
    final storedLocale = AppTranslations.localeFromCode(
      _box.read<String>(_storageKey),
    );
    final storedLocaleIsSupported = AppTranslations.isProductionReady(storedLocale);
    selectedLocale.value =
        storedLocaleIsSupported ? storedLocale : AppTranslations.fallbackLocale;
    hasSelectedLanguage.value =
        storedLocaleIsSupported && (_box.read<bool>(_hasSelectedStorageKey) ?? false);
  }

  void changeLanguage(Locale locale, {bool markSelected = true}) {
    final safeLocale =
        AppTranslations.isProductionReady(locale)
            ? locale
            : AppTranslations.fallbackLocale;
    selectedLocale.value = safeLocale;
    _box.write(_storageKey, safeLocale.toLanguageTag());
    if (markSelected) {
      hasSelectedLanguage.value = true;
      _box.write(_hasSelectedStorageKey, true);
    }
    Get.updateLocale(safeLocale);
  }

  String get currentLanguageLabel {
    final language = AppTranslations.languageFor(selectedLocale.value);
    return '${language.nativeLabel} (${language.label})';
  }
}
