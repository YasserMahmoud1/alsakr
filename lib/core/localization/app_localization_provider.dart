import 'package:alsaqr/core/localization/app_locale.dart';
import 'package:alsaqr/core/localization/app_localization_enum.dart';
import 'package:alsaqr/core/shared_prefs/shared_prefs_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final languagePrefProvider =
    NotifierProvider<LanguagePrefNotifier, AppLocalizationEnum>(
      LanguagePrefNotifier.new,
    );

class LanguagePrefNotifier extends Notifier<AppLocalizationEnum> {
  @override
  AppLocalizationEnum build() {
    final prefs = ref.watch(sharedPreferencesProvider);
    final savedCode = prefs.getString(AppLocale.locale);

    if (savedCode == null) {
      return AppLocalizationEnum.system;
    } else if (savedCode.contains(AppLocale.ar)) {
      return AppLocalizationEnum.arabic;
    } else if (savedCode.contains(AppLocale.en)) {
      return AppLocalizationEnum.english;
    } else {
      return AppLocalizationEnum.system;
    }
  }

  void setLanguage(AppLocalizationEnum language) {
    state = language;
  }
}
