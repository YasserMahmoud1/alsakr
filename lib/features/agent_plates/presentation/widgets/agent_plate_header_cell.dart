import 'package:alsaqr/core/themes/text_styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AgentPlateHeaderCell extends StatelessWidget {
  final String title;
  final Color borderColor;
  final int flex;

  const AgentPlateHeaderCell({
    super.key,
    required this.title,
    required this.borderColor,
    this.flex = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 12.h, horizontal: 8.w),
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: borderColor)),
        ),
        child: Text(
          title,
          style: AppTextStyles.font14Bold(context),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
