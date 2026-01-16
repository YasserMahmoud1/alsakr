import 'package:alsaqr/core/themes/text_styles/app_text_styles.dart';
import 'package:flutter/material.dart';

class AgentPlateCell extends StatelessWidget {
  final String text;
  final Color borderColor;
  final int flex;
  final bool isBold;
  final Color? textColor;

  const AgentPlateCell({
    super.key,
    required this.text,
    required this.borderColor,
    this.flex = 1,
    this.isBold = false,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: borderColor)),
        ),
        child: Text(
          text,
          style: AppTextStyles.font14Regular(context).copyWith(
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: textColor,
          ),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
