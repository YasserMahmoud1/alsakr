import 'package:alsaqr/core/localization/app_locale.dart';
import 'package:alsaqr/core/services/auth_service.dart';
import 'package:alsaqr/core/localization/app_localization.dart';
import 'package:alsaqr/core/localization/app_localization_enum.dart';
import 'package:alsaqr/core/localization/app_localization_provider.dart';
import 'package:alsaqr/features/profile/logic/profile_stat_notifier.dart';

import 'package:alsaqr/core/themes/colors/app_colors.dart';
import 'package:alsaqr/core/themes/mode_provider/app_mode_provider.dart';
import 'package:alsaqr/core/themes/text_styles/app_text_styles.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(appModeProvider);
    final languageProvider = ref.watch(languagePrefProvider);
    final statsAsync = ref.watch(profileStatNotifierProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark
        ? AppColors.bottomNavBarBackgroundDark
        : Colors.white;
    // Text color on top of primary color (Gold)
    final onPrimaryColor = AppColors.scaffoldBackground(context);

    return Scaffold(
      backgroundColor: AppColors.scaffoldBackground(context),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            floating: false,
            expandedHeight: 180.h,
            backgroundColor: AppColors.primaryColor(context),
            automaticallyImplyLeading: false, // Remove back button
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  color: AppColors.primaryColor(context),
                ),
                padding: EdgeInsets.symmetric(horizontal: 20.w),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 30.h), // Adjust for status bar/spacing
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 30.r,
                          backgroundColor: onPrimaryColor.withValues(
                            alpha: 0.2,
                          ),
                          child: Icon(
                            Icons.person,
                            size: 32.sp,
                            color: onPrimaryColor,
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Text(
                          ref
                                  .watch(authServiceProvider)
                                  .currentUser
                                  ?.userMetadata?['full_name'] ??
                              "",
                          style: AppTextStyles.fontHeading(context).copyWith(
                            color: onPrimaryColor,
                            fontSize: 20.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionHeader(context, "Settings"),
                  SizedBox(height: 12.h),

                  // Appearance Card
                  _buildSettingsCard(
                    context,
                    title: AppLocalization.appearanceKey.tr(),
                    icon: Icons.palette_outlined,
                    child: _buildDropdown<ThemeMode>(
                      context: context,
                      value: themeMode,
                      items: [
                        DropdownMenuItem(
                          value: ThemeMode.light,
                          child: Text(AppLocalization.lightModeKey.tr()),
                        ),
                        DropdownMenuItem(
                          value: ThemeMode.dark,
                          child: Text(AppLocalization.darkModeKey.tr()),
                        ),
                        DropdownMenuItem(
                          value: ThemeMode.system,
                          child: Text(AppLocalization.systemModeKey.tr()),
                        ),
                      ],
                      onChanged: (mode) {
                        if (mode != null) {
                          ref.read(appModeProvider.notifier).setMode(mode);
                        }
                      },
                    ),
                    surfaceColor: surfaceColor,
                  ),
                  SizedBox(height: 16.h),

                  // Language Card
                  _buildSettingsCard(
                    context,
                    title: AppLocalization.languageKey.tr(),
                    icon: Icons.language_outlined,
                    child: Builder(
                      builder: (context) {
                        // EasyLocalization saves using 'locale' key usually.
                        // We check if a specific locale is saved to determine if we are in "System" mode.
                        // Note: This relies on implementation details of EasyLocalization.
                        // Ideally, we'd just show the current locale, but to support "System" UI:

                        // For now we will just show the current locale or null if we want "System" to be default?
                        // Actually, without peeking prefs, we can't distinguishing "System (en)" from "English".
                        // Let's simplified: If the user selects System, we clear prefs.
                        // But UI will show the resulting locale.
                        // To show "System" selected, we need to know.

                        return _buildDropdown<AppLocalizationEnum>(
                          context: context,
                          value: languageProvider,
                          items: [
                            DropdownMenuItem(
                              value: AppLocalizationEnum.english,
                              child: Text(AppLocalization.englishKey.tr()),
                            ),
                            DropdownMenuItem(
                              value: AppLocalizationEnum.arabic,
                              child: Text(AppLocalization.arabicKey.tr()),
                            ),
                            DropdownMenuItem(
                              value: AppLocalizationEnum.system,
                              child: Text(AppLocalization.systemModeKey.tr()),
                            ),
                          ],
                          onChanged: (newLocale) async {
                            if (newLocale == AppLocalizationEnum.system) {
                              // User selected System
                              // 1. Reset the locale to device locale just in case
                              await context.resetLocale();
                              ref
                                  .read(languagePrefProvider.notifier)
                                  .setLanguage(AppLocalizationEnum.system);
                            } else if (newLocale ==
                                AppLocalizationEnum.arabic) {
                              // User selected arabic locale
                              await context.setLocale(Locale(AppLocale.ar));
                              ref
                                  .read(languagePrefProvider.notifier)
                                  .setLanguage(AppLocalizationEnum.arabic);
                            } else if (newLocale ==
                                AppLocalizationEnum.english) {
                              // User selected english locale
                              await context.setLocale(Locale(AppLocale.en));
                              ref
                                  .read(languagePrefProvider.notifier)
                                  .setLanguage(AppLocalizationEnum.english);
                            }
                          },
                        );
                      },
                    ),
                    surfaceColor: surfaceColor,
                  ),
                  SizedBox(height: 32.h),

                  _buildSectionHeader(context, "Stats"),
                  SizedBox(height: 12.h),

                  // Found Plates Card
                  Container(
                    padding: EdgeInsets.all(20.w),
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(16.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                      border: Border.all(
                        color: AppColors.primaryColor(
                          context,
                        ).withValues(alpha: 0.1),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(12.w),
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor(
                              context,
                            ).withValues(alpha: 0.1),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.assignment_turned_in_outlined,
                            color: AppColors.primaryColor(context),
                            size: 24.sp,
                          ),
                        ),
                        SizedBox(width: 16.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppLocalization.foundPlatesKey.tr(),
                                style: AppTextStyles.fontBody(context).copyWith(
                                  color: AppColors.textGrey(context),
                                  fontSize: 14.sp,
                                ),
                              ),
                              SizedBox(height: 4.h),
                              statsAsync.when(
                                data: (stats) => Text(
                                  stats.foundPlates.toString(),
                                  style: AppTextStyles.fontHeading(context)
                                      .copyWith(
                                        fontSize: 24.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                loading: () => SizedBox(
                                  height: 24.h,
                                  width: 24.w,
                                  child: const CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                                error: (err, stack) => Text(
                                  "0",
                                  style: AppTextStyles.fontHeading(context)
                                      .copyWith(
                                        fontSize: 24.sp,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 48.h),

                  // Logout Button
                  SizedBox(
                    width: double.infinity,
                    height: 56.h,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryColor(
                          context,
                        ).withValues(alpha: 0.1),
                        foregroundColor: AppColors.primaryColor(context),
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        side: BorderSide(
                          color: AppColors.primaryColor(context),
                        ),
                      ),
                      onPressed: () async {
                        await ref.read(authServiceProvider).signOut();
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.logout),
                          SizedBox(width: 8.w),
                          Text(
                            AppLocalization.logoutKey.tr(),
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: 24.h), // Bottom spacing
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Text(
      title,
      style: AppTextStyles.fontBody(context).copyWith(
        fontWeight: FontWeight.bold,
        color: AppColors.textGrey(context),
        fontSize: 14.sp,
      ),
    );
  }

  Widget _buildSettingsCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Widget child,
    required Color surfaceColor,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textGrey(context), size: 22.sp),
          SizedBox(width: 12.w),
          Expanded(
            child: Text(
              title,
              style: AppTextStyles.fontBody(
                context,
              ).copyWith(fontWeight: FontWeight.w600, fontSize: 16.sp),
            ),
          ),
          SizedBox(width: 12.w),
          SizedBox(width: 140.w, child: child),
        ],
      ),
    );
  }

  Widget _buildDropdown<T>({
    required BuildContext context,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    return DropdownButtonHideUnderline(
      child: DropdownButton2<T>(
        value: value,
        items: items
            .map(
              (item) => DropdownMenuItem<T>(
                value: item.value,
                child: DefaultTextStyle(
                  style: AppTextStyles.fontBody(
                    context,
                  ).copyWith(fontSize: 14.sp, fontWeight: FontWeight.w500),
                  child: item.child,
                ),
              ),
            )
            .toList(),
        onChanged: onChanged,
        isExpanded: true,
        buttonStyleData: ButtonStyleData(
          height: 40.h,
          width: 140.w,
          padding: EdgeInsets.symmetric(horizontal: 8.w),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8.r),
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.black26
                : Colors.grey.shade100,
          ),
        ),
        iconStyleData: IconStyleData(
          icon: Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.textGrey(context),
            size: 20.sp,
          ),
        ),
        dropdownStyleData: DropdownStyleData(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12.r),
            color: Theme.of(context).cardColor,
          ),
          offset: const Offset(0, -4),
        ),
        menuItemStyleData: MenuItemStyleData(
          padding: EdgeInsets.symmetric(horizontal: 12.w),
        ),
      ),
    );
  }
}
