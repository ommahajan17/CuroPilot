import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../Controller/language_controller.dart';
import '../Localization/app_translations.dart';
import 'curopilot_splash_screen.dart';

class LanguageGateView extends StatelessWidget {
  const LanguageGateView({super.key});

  @override
  Widget build(BuildContext context) {
    final languageController = Get.find<LanguageController>();

    return Obx(() {
      if (languageController.hasSelectedLanguage.value) {
        return const SplashView();
      }
      return const LanguageSelectionView(isFirstLaunch: true);
    });
  }
}

class LanguageSelectionView extends StatelessWidget {
  final bool isFirstLaunch;

  const LanguageSelectionView({super.key, this.isFirstLaunch = false});

  @override
  Widget build(BuildContext context) {
    final languageController = Get.find<LanguageController>();
    final Color primaryBlue = const Color(0xFF2E6FF3);
    final readyLanguages = AppTranslations.productionLanguages;
    final upcomingLanguages =
        AppTranslations.supportedLanguages
            .where((language) => !language.isProductionReady)
            .toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 34, 24, 28),
              decoration: BoxDecoration(
                color: primaryBlue,
                borderRadius: const BorderRadius.vertical(
                  bottom: Radius.circular(28),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'app_name'.tr,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'choose_language'.tr,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'choose_language_body'.tr,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(20),
                children: [
                  ...readyLanguages.map(
                    (language) => Obx(() {
                      final selected =
                          languageController
                              .selectedLocale
                              .value
                              .languageCode ==
                          language.locale.languageCode;
                      return _LanguageTile(
                        language: language,
                        selected: selected,
                        enabled: true,
                        onTap: () {
                          languageController.changeLanguage(language.locale);
                          if (!isFirstLaunch) Get.back();
                        },
                      );
                    }),
                  ),
                  if (upcomingLanguages.isNotEmpty) ...[
                    const SizedBox(height: 18),
                    Text(
                      'coming_after_review'.tr,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ...upcomingLanguages.map(
                      (language) => _LanguageTile(
                        language: language,
                        selected: false,
                        enabled: false,
                        translatedCount:
                            AppTranslations.translatedCountFor(language.locale),
                        totalCount: AppTranslations.totalStringCount,
                        onTap: null,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LanguageTile extends StatelessWidget {
  final SupportedLanguage language;
  final bool selected;
  final bool enabled;
  final int? translatedCount;
  final int? totalCount;
  final VoidCallback? onTap;

  const _LanguageTile({
    required this.language,
    required this.selected,
    required this.enabled,
    this.translatedCount,
    this.totalCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final Color primaryBlue = const Color(0xFF2E6FF3);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: enabled ? Colors.white : Colors.grey.shade100,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: selected ? primaryBlue : Colors.grey.shade200,
          width: selected ? 2 : 1,
        ),
      ),
      child: ListTile(
        enabled: enabled,
        onTap: onTap,
        leading: Icon(
          selected
              ? Icons.radio_button_checked_rounded
              : Icons.radio_button_off_rounded,
          color:
              selected
                  ? primaryBlue
                  : enabled
                      ? Colors.grey.shade400
                      : Colors.grey.shade300,
        ),
        title: Text(
          language.nativeLabel,
          style: TextStyle(
            color: enabled ? Colors.black87 : Colors.grey.shade500,
            fontWeight: FontWeight.w900,
          ),
        ),
        subtitle: Text(
          enabled
              ? language.label
              : '${'language_in_review'.trParams({'language': language.label})} (${translatedCount ?? 0}/${totalCount ?? 0})',
          style: TextStyle(color: Colors.grey.shade600),
        ),
      ),
    );
  }
}
