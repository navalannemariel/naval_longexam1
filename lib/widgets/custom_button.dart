import 'package:flutter/material.dart';
import 'package:naval_longexam1/constants.dart';
import 'package:naval_longexam1/widgets/custom_text.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final Color? backgroundColor;
  final Color? textColor;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.backgroundColor,
    this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor ?? YEL_PINK,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(vertical: 14),
      ),
      onPressed: onPressed,
      child: CustomText(
        text: text,
        fontSize: 16,
        color: textColor ?? Colors.white,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}