import 'package:alsaqr/core/localization/app_localization.dart';
import 'package:alsaqr/core/themes/colors/app_colors.dart';
import 'package:alsaqr/core/themes/text_styles/app_text_styles.dart';
import 'package:alsaqr/features/agent_plates/data/models/agent_model/agent_model.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AgentPlatesSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final String selectedFilter;
  final VoidCallback onFilterTap;
  final ValueChanged<String> onFilterChanged;
  final List<AgentModel> agents;

  const AgentPlatesSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClear,
    required this.selectedFilter,
    required this.onFilterTap,
    required this.onFilterChanged,
    required this.agents,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: EdgeInsets.all(16.w),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: AppColors.textGrey(context).withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          Icon(Icons.search, color: AppColors.textGrey(context), size: 24.sp),
          SizedBox(width: 12.w),
          Expanded(
            child: TextField(
              controller: controller,
              onChanged: onChanged,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: AppLocalization.searchKey.tr(),
                hintStyle: AppTextStyles.font14Regular(
                  context,
                ).copyWith(color: AppColors.textGrey(context)),
                isDense: true,
              ),
              style: AppTextStyles.font14Regular(context),
            ),
          ),
          if (selectedFilter != 'all') ...[
            SizedBox(width: 8.w),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: AppColors.primaryColor(context).withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                selectedFilter == 'checked'
                    ? AppLocalization.checkedKey.tr()
                    : selectedFilter,
                style: AppTextStyles.font14Regular(context).copyWith(
                  color: AppColors.primaryColor(context),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
          if (controller.text.isNotEmpty || selectedFilter != 'all') ...[
            SizedBox(width: 8.w),
            GestureDetector(
              onTap: onClear,
              child: Icon(
                Icons.close,
                color: AppColors.textGrey(context),
                size: 20.sp,
              ),
            ),
          ],
          Container(
            height: 24.h,
            width: 1,
            color: AppColors.textGrey(context).withValues(alpha: 0.2),
            margin: EdgeInsets.symmetric(horizontal: 8.w),
          ),
          Theme(
            data: Theme.of(context).copyWith(
              popupMenuTheme: PopupMenuThemeData(
                color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                surfaceTintColor: isDark
                    ? const Color(0xFF1E1E1E)
                    : Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
            child: PopupMenuButton<String>(
              constraints: BoxConstraints(maxHeight: 400.h, maxWidth: 300.w),
              icon: Icon(
                Icons.tune,
                color: selectedFilter != 'all'
                    ? AppColors.primaryColor(context)
                    : AppColors.textGrey(context),
                size: 24.sp,
              ),
              tooltip: AppLocalization.filterKey.tr(),
              onOpened: onFilterTap,
              onSelected: onFilterChanged,
              itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                _buildPopupMenuItem(
                  context,
                  AppLocalization.allKey.tr(),
                  'all',
                  selectedFilter,
                ),
                _buildPopupMenuItem(
                  context,
                  AppLocalization.checkedKey.tr(),
                  'checked',
                  selectedFilter,
                ),
                if (agents.isNotEmpty) ...[
                  const PopupMenuDivider(),
                  ...agents.map(
                    (agent) => _buildPopupMenuItem(
                      context,
                      agent.agent,
                      agent.agent,
                      selectedFilter,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  PopupMenuItem<String> _buildPopupMenuItem(
    BuildContext context,
    String label,
    String value,
    String selectedFilter,
  ) {
    final isSelected = selectedFilter == value;
    return PopupMenuItem<String>(
      value: value,
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.font14Regular(context).copyWith(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? AppColors.primaryColor(context) : null,
              ),
            ),
          ),
          if (isSelected)
            Icon(
              Icons.check,
              size: 18.sp,
              color: AppColors.primaryColor(context),
            ),
        ],
      ),
    );
  }
}
