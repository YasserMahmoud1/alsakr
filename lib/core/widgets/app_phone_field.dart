import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:alsaqr/core/themes/colors/app_colors.dart';

class Country {
  final String name;
  final String code;
  final String flag;

  Country({required this.name, required this.code, required this.flag});
}

class AppPhoneField extends StatefulWidget {
  const AppPhoneField({
    super.key,
    required this.controller,
    required this.labelText,
    this.hintText = 'Enter your phone number',
  });

  final TextEditingController controller;
  final String labelText;
  final String hintText;

  @override
  State<AppPhoneField> createState() => _AppPhoneFieldState();
}

class _AppPhoneFieldState extends State<AppPhoneField> {
  final List<Country> countries = [
    Country(name: 'Egypt', code: '+20', flag: '🇪🇬'),
    Country(name: 'Saudi Arabia', code: '+966', flag: '🇸🇦'),
    Country(name: 'UAE', code: '+971', flag: '🇦🇪'),
  ];

  late Country selectedCountry;
  bool isValidFormat = false;

  @override
  void initState() {
    super.initState();
    selectedCountry = countries[0];
    widget.controller.addListener(_validatePhoneNumber);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_validatePhoneNumber);
    super.dispose();
  }

  void _validatePhoneNumber() {
    final text = widget.controller.text.replaceAll('-', '');
    setState(() {
      // Validate based on selected country
      if (selectedCountry.code == '+20') {
        // Egypt: 10 digits
        isValidFormat = text.length == 10;
      } else if (selectedCountry.code == '+966') {
        // Saudi Arabia: 9 digits
        isValidFormat = text.length == 9;
      } else if (selectedCountry.code == '+971') {
        // UAE: 9 digits
        isValidFormat = text.length == 9;
      }
    });
  }

  String _formatPhoneNumber(String value) {
    final digits = value.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer();

    if (selectedCountry.code == '+20') {
      // Egypt format: XXX-XXX-XXXX
      for (int i = 0; i < digits.length && i < 10; i++) {
        if (i == 3 || i == 6) buffer.write('-');
        buffer.write(digits[i]);
      }
    } else if (selectedCountry.code == '+966' ||
        selectedCountry.code == '+971') {
      // KSA/UAE format: XX-XXX-XXXX
      for (int i = 0; i < digits.length && i < 9; i++) {
        if (i == 2 || i == 5) buffer.write('-');
        buffer.write(digits[i]);
      }
    }

    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8.h,
      children: [
        Text(
          widget.labelText,
          style: TextStyle(color: AppColors.textGrey(context), fontSize: 16.sp),
        ),
        Theme(
          data: Theme.of(context).copyWith(
            textSelectionTheme: TextSelectionThemeData(
              cursorColor: AppColors.primaryColor(context),
              selectionColor: AppColors.primaryColor(context).withValues(alpha: 0.3),
              selectionHandleColor: AppColors.primaryColor(context),
            ),
          ),
          child: TextFormField(
            controller: widget.controller,
            keyboardType: TextInputType.phone,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(
                selectedCountry.code == '+20' ? 10 : 9,
              ),
              _PhoneNumberFormatter(_formatPhoneNumber),
            ],
            decoration: InputDecoration(
              prefixIcon: SizedBox(
                width: 100.w,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(width: 8.w),
                    PopupMenuButton<Country>(
                      initialValue: selectedCountry,
                      onSelected: (Country country) {
                        setState(() {
                          selectedCountry = country;
                          widget.controller.clear();
                          isValidFormat = false;
                        });
                      },
                      itemBuilder: (BuildContext context) {
                        return countries.map((Country country) {
                          return PopupMenuItem<Country>(
                            value: country,
                            child: Row(
                              spacing: 8.w,
                              children: [
                                Text(
                                  country.flag,
                                  style: TextStyle(fontSize: 20.sp),
                                ),
                                Text(
                                  country.code,
                                  style: TextStyle(
                                    color: AppColors.scaffoldBackground(context),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14.sp,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList();
                      },
                      child: Row(
                        spacing: 4.w,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            selectedCountry.flag,
                            style: TextStyle(fontSize: 20.sp),
                          ),
                          Text(
                            selectedCountry.code,
                            style: TextStyle(
                              color: AppColors.primaryColor(context),
                              fontWeight: FontWeight.w600,
                              fontSize: 14.sp,
                            ),
                          ),
                          Icon(
                            Icons.arrow_drop_down,
                            color: AppColors.primaryColor(context),
                            size: 20.sp,
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 1.w,
                      height: 24.h,
                      color: AppColors.textGrey(context),
                      margin: EdgeInsets.only(left: 4.w),
                    ),
                  ],
                ),
              ),
              suffixIcon: isValidFormat
                  ? Icon(Icons.check_circle, color: Colors.green, size: 24.sp)
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(color: AppColors.primaryColor(context)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(color: AppColors.primaryColor(context)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.r),
                borderSide: BorderSide(color: AppColors.tffBorderColor(context)),
              ),
              hintText: widget.hintText,
              hintStyle: TextStyle(color: AppColors.textGrey(context), fontSize: 14.sp),
            ),
            cursorColor: AppColors.primaryColor(context),
            style: TextStyle(color: AppColors.inverseScaffoldBackground(context), fontSize: 16.sp),
          ),
        ),
      ],
    );
  }
}

class _PhoneNumberFormatter extends TextInputFormatter {
  final String Function(String) formatter;

  _PhoneNumberFormatter(this.formatter);

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final formatted = formatter(newValue.text);
    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
