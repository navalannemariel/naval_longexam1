import 'package:flutter/material.dart';
import 'package:naval_longexam1/constants.dart';
import 'package:naval_longexam1/widgets/custom_text.dart';

class CustomDialogs {
  static void showAlert(BuildContext context, String title, String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: CustomText(text: title, fontSize: 18, fontWeight: FontWeight.bold, color: YEL_PINK),
        content: CustomText(text: message, fontSize: 14),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const CustomText(text: 'OK', fontSize: 14, color: YEL_PINK, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}