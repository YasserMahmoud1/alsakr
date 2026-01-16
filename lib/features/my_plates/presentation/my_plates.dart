import 'package:alsaqr/core/localization/app_localization.dart';
import 'package:alsaqr/core/themes/colors/app_colors.dart';
import 'package:alsaqr/core/themes/text_styles/app_text_styles.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MyPlates extends StatefulWidget {
  const MyPlates({super.key});

  @override
  State<MyPlates> createState() => _MyPlatesState();
}

class _MyPlatesState extends State<MyPlates> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  String _selectedFilter = "all"; // 'all', 'Sedan', 'SUV', 'Truck'

  // Dummy Data with 'isChecked'
  late List<Map<String, dynamic>> _plates;

  @override
  void initState() {
    super.initState();
    _plates = [
      {
        'plate': 'أ ب ج ١ ٢ ٣ ٤',
        'type': 'Sedan',
        'location': 'Riyadh',
        'chassis': '1234567890ABC',
        'isChecked': false,
      },
      {
        'plate': 'س ص ع ٥ ٦ ٧ ٨',
        'type': 'SUV',
        'location': 'Jeddah',
        'chassis': '0987654321XYZ',
        'isChecked': true,
      },
      {
        'plate': 'ك س ا ٩ ٩ ٩ ٩',
        'type': 'Truck',
        'location': 'Dammam',
        'chassis': '1122334455KSA',
        'isChecked': false,
      },
      {
        'plate': 'د هـ ف ٤ ٣ ٢ ١',
        'type': 'Hatchback',
        'location': 'Riyadh',
        'chassis': '5678901234DEF',
        'isChecked': false,
      },
      {
        'plate': 'ج ح خ ٨ ٧ ٦ ٥',
        'type': 'Coupe',
        'location': 'Jeddah',
        'chassis': '6543210987GHI',
        'isChecked': false,
      },
      {
        'plate': 'ل م ن ١ ١ ١ ١',
        'type': 'Truck',
        'location': 'Dammam',
        'chassis': '9988776655LMN',
        'isChecked': true,
      },
      {
        'plate': 'ط ظ ع ٢ ٢ ٢ ٢',
        'type': 'Sedan',
        'location': 'Mecca',
        'chassis': '1112223334OPQ',
        'isChecked': false,
      },
      {
        'plate': 'ر س ت ٣ ٣ ٣ ٣',
        'type': 'SUV',
        'location': 'Medina',
        'chassis': '4445556667RST',
        'isChecked': false,
      },
    ];
  }

  List<Map<String, dynamic>> get _filteredPlates {
    return _plates.where((plate) {
      final matchesSearch =
          plate['plate'].toString().toLowerCase().contains(
            _searchQuery.toLowerCase(),
          ) ||
          plate['chassis'].toString().toLowerCase().contains(
            _searchQuery.toLowerCase(),
          );

      bool matchesFilter = true;
      if (_selectedFilter == 'all' || _selectedFilter == 'all_types') {
        matchesFilter = true;
      } else if (_selectedFilter == 'checked') {
        matchesFilter = plate['isChecked'] == true;
      } else {
        matchesFilter = plate['type'] == _selectedFilter;
      }

      return matchesSearch && matchesFilter;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  PopupMenuItem<String> _buildPopupMenuItem(String label, String value) {
    final isSelected = _selectedFilter == value;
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

  Widget _buildEditableCell({
    required String value,
    required ValueChanged<String> onChanged,
    TextStyle? style,
  }) {
    return TextFormField(
      initialValue: value,
      onChanged: onChanged,
      style: style,
      textAlign: TextAlign.center,
      decoration: const InputDecoration(
        border: InputBorder.none,
        isDense: true,
        contentPadding: EdgeInsets.zero,
      ),
    );
  }

  Widget _buildGridCell({
    required Widget child,
    required int flex,
    bool showBorder = true,
  }) {
    return Expanded(
      flex: flex,
      child: Container(
        height: double.infinity,
        decoration: showBorder
            ? BoxDecoration(
                border: Border(
                  right: BorderSide(
                    color: AppColors.textGrey(context).withOpacity(0.2),
                  ),
                ),
              )
            : null,
        padding: EdgeInsets.symmetric(horizontal: 8.w),
        alignment: Alignment.center,
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // Search Bar & Filter
          Container(
            margin: EdgeInsets.all(16.w),
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF1E1E1E)
                  : Colors.white,
              borderRadius: BorderRadius.circular(16.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border.all(
                color: AppColors.textGrey(context).withOpacity(0.2),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.search,
                  color: AppColors.textGrey(context),
                  size: 24.sp,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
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
                Container(
                  height: 24.h,
                  width: 1,
                  color: AppColors.textGrey(context).withOpacity(0.2),
                  margin: EdgeInsets.symmetric(horizontal: 8.w),
                ),
                Theme(
                  data: Theme.of(context).copyWith(
                    popupMenuTheme: PopupMenuThemeData(
                      color: Theme.of(context).brightness == Brightness.dark
                          ? const Color(0xFF1E1E1E)
                          : Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  ),
                  child: PopupMenuButton<String>(
                    icon: Icon(
                      Icons.tune,
                      color: _selectedFilter != 'all'
                          ? AppColors.primaryColor(context)
                          : AppColors.textGrey(context),
                      size: 24.sp,
                    ),
                    tooltip: AppLocalization.filterKey.tr(),
                    onSelected: (String value) {
                      setState(() {
                        _selectedFilter = value;
                      });
                    },
                    itemBuilder: (BuildContext context) =>
                        <PopupMenuEntry<String>>[
                          _buildPopupMenuItem(
                            AppLocalization.allKey.tr(),
                            'all',
                          ),
                          _buildPopupMenuItem(
                            AppLocalization.checkedKey.tr(),
                            'checked',
                          ),
                          const PopupMenuDivider(),
                          _buildPopupMenuItem(
                            AppLocalization.allTypesKey.tr(),
                            'all_types',
                          ),
                          _buildPopupMenuItem(
                            AppLocalization.sedanKey.tr(),
                            'Sedan',
                          ),
                          _buildPopupMenuItem(
                            AppLocalization.suvKey.tr(),
                            'SUV',
                          ),
                          _buildPopupMenuItem(
                            AppLocalization.truckKey.tr(),
                            'Truck',
                          ),
                          _buildPopupMenuItem(
                            AppLocalization.hatchbackKey.tr(),
                            'Hatchback',
                          ),
                          _buildPopupMenuItem(
                            AppLocalization.coupeKey.tr(),
                            'Coupe',
                          ),
                          _buildPopupMenuItem(
                            AppLocalization.minivanKey.tr(),
                            'Minivan',
                          ),
                        ],
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: 700.w,
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(
                      color: AppColors.textGrey(context).withOpacity(0.2),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Headers Row
                      Container(
                        height: 48.h,
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor(context).withAlpha(15),
                          border: Border(
                            bottom: BorderSide(
                              color: AppColors.textGrey(
                                context,
                              ).withOpacity(0.2),
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            _buildGridCell(
                              flex: 2,
                              child: Text(
                                AppLocalization.plateNumberKey.tr(),
                                style: AppTextStyles.font14Bold(context),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            _buildGridCell(
                              flex: 3,
                              child: Text(
                                AppLocalization.chassisNumberKey.tr(),
                                style: AppTextStyles.font14Bold(context),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            _buildGridCell(
                              flex: 2,
                              child: Text(
                                AppLocalization.carTypeKey.tr(),
                                style: AppTextStyles.font14Bold(context),
                                textAlign: TextAlign.center,
                              ),
                            ),
                            _buildGridCell(
                              flex: 2,
                              showBorder: false,
                              child: Text(
                                AppLocalization.locationKey.tr(),
                                style: AppTextStyles.font14Bold(context),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // List of Rows
                      Expanded(
                        child: ListView.separated(
                          padding: EdgeInsets.zero,
                          itemCount: _filteredPlates.length,
                          separatorBuilder: (context, index) => Divider(
                            height: 1,
                            thickness: 1,
                            color: AppColors.textGrey(context).withOpacity(0.2),
                          ),
                          itemBuilder: (context, index) {
                            final plate = _filteredPlates[index];
                            final isChecked = plate['isChecked'] as bool;

                            return GestureDetector(
                              key: ObjectKey(plate),
                              onLongPress: () {
                                _showActionSheet(context, plate);
                              },
                              child: Container(
                                color: isChecked
                                    ? AppColors.primaryColor(
                                        context,
                                      ).withOpacity(0.1)
                                    : Colors.transparent,
                                height: 56.h,
                                child: Row(
                                  children: [
                                    _buildGridCell(
                                      flex: 2,
                                      child: _buildEditableCell(
                                        value: plate['plate']!,
                                        onChanged: (val) {
                                          plate['plate'] = val;
                                        },
                                        style:
                                            AppTextStyles.font14Regular(
                                              context,
                                            ).copyWith(
                                              fontWeight: isChecked
                                                  ? FontWeight.bold
                                                  : FontWeight.normal,
                                            ),
                                      ),
                                    ),
                                    _buildGridCell(
                                      flex: 3,
                                      child: _buildEditableCell(
                                        value: plate['chassis']!,
                                        onChanged: (val) {
                                          plate['chassis'] = val;
                                        },
                                        style: AppTextStyles.font14Regular(
                                          context,
                                        ),
                                      ),
                                    ),
                                    _buildGridCell(
                                      flex: 2,
                                      child: _buildEditableCell(
                                        value: plate['type']!,
                                        onChanged: (val) {
                                          plate['type'] = val;
                                        },
                                        style: AppTextStyles.font14Regular(
                                          context,
                                        ),
                                      ),
                                    ),
                                    _buildGridCell(
                                      flex: 2,
                                      showBorder: false,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          InkWell(
                                            onTap: () {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    "Location Clicked: ${plate['location']}",
                                                  ),
                                                ),
                                              );
                                            },
                                            borderRadius: BorderRadius.circular(
                                              4.r,
                                            ),
                                            child: Padding(
                                              padding: EdgeInsets.all(4.w),
                                              child: Icon(
                                                Icons.location_on,
                                                size: 16.sp,
                                                color: AppColors.primaryColor(
                                                  context,
                                                ),
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            child: _buildEditableCell(
                                              value: plate['location']!,
                                              onChanged: (val) {
                                                plate['location'] = val;
                                              },
                                              style:
                                                  AppTextStyles.font14Regular(
                                                    context,
                                                  ).copyWith(
                                                    color:
                                                        AppColors.primaryColor(
                                                          context,
                                                        ),
                                                    decoration: TextDecoration
                                                        .underline,
                                                    decorationColor:
                                                        AppColors.primaryColor(
                                                          context,
                                                        ),
                                                  ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showActionSheet(BuildContext context, Map<String, dynamic> plate) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Drag Handle
              Center(
                child: Container(
                  width: 48.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: AppColors.textGrey(context).withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              SizedBox(height: 24.h),
              // Title
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        plate['plate'] ?? '',
                        style: AppTextStyles.font18SemiBold(context),
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        plate['chassis'] ?? '',
                        style: AppTextStyles.font14Regular(
                          context,
                        ).copyWith(color: AppColors.textGrey(context)),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 24.h),
              Divider(color: AppColors.textGrey(context).withOpacity(0.1)),
              // Toggle Checked Status Action
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor(context).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(
                    Icons.check_circle,
                    color: AppColors.primaryColor(context),
                    size: 20.sp,
                  ),
                ),
                title: Text(
                  plate['isChecked'] ? "Unmark as Check" : "Mark as Checked",
                  style: AppTextStyles.font16Medium(context),
                ),
                trailing: Switch(
                  value: plate['isChecked'],
                  onChanged: (val) {
                    setState(() {
                      plate['isChecked'] = val;
                    });
                    Navigator.pop(context);
                  },
                ),
                onTap: () {
                  setState(() {
                    plate['isChecked'] = !plate['isChecked'];
                  });
                  Navigator.pop(context);
                },
              ),
              Divider(color: AppColors.textGrey(context).withOpacity(0.1)),
              // Edit Option
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(Icons.edit, color: Colors.blue, size: 20.sp),
                ),
                title: Text(
                  AppLocalization.editKey.tr(),
                  style: AppTextStyles.font16Medium(context),
                ),
                trailing: Icon(
                  Icons.arrow_forward_ios,
                  size: 14.sp,
                  color: AppColors.textGrey(context),
                ),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              Divider(color: AppColors.textGrey(context).withOpacity(0.1)),
              // Delete Option
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Icon(Icons.delete, color: Colors.red, size: 20.sp),
                ),
                title: Text(
                  AppLocalization.deleteKey.tr(),
                  style: AppTextStyles.font16Medium(
                    context,
                  ).copyWith(color: Colors.red),
                ),
                trailing: Icon(
                  Icons.arrow_forward_ios,
                  size: 14.sp,
                  color: AppColors.textGrey(context),
                ),
                onTap: () {
                  Navigator.pop(context);
                },
              ),
              SizedBox(height: 16.h),
            ],
          ),
        );
      },
    );
  }
}
