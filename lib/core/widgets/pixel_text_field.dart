import 'package:flutter/material.dart';
import 'package:naik_level/core/theme/pixel_colors.dart';
import 'package:naik_level/core/theme/pixel_theme.dart';

/// Input teks bergaya pixel: border tebal, sudut tajam.
class PixelTextField extends StatelessWidget {
  const PixelTextField({
    required this.controller,
    required this.label,
    this.validator,
    this.maxLength,
    this.textInputAction,
    this.hintText,
    super.key,
  });

  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;
  final int? maxLength;
  final TextInputAction? textInputAction;
  final String? hintText;

  @override
  Widget build(BuildContext context) {
    const inputStyle = TextStyle(
      fontFamily: PixelFonts.body,
      fontSize: 18,
      color: PixelColors.textPrimary,
    );

    return TextFormField(
      controller: controller,
      validator: validator,
      maxLength: maxLength,
      textInputAction: textInputAction,
      style: inputStyle,
      cursorColor: PixelColors.gold,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        labelStyle: const TextStyle(
          fontFamily: PixelFonts.body,
          fontSize: 16,
          color: PixelColors.textMuted,
        ),
        hintStyle: const TextStyle(
          fontFamily: PixelFonts.body,
          fontSize: 16,
          color: PixelColors.textMuted,
        ),
        counterStyle: const TextStyle(
          fontFamily: PixelFonts.body,
          fontSize: 12,
          color: PixelColors.textMuted,
        ),
        errorStyle: const TextStyle(
          fontFamily: PixelFonts.body,
          fontSize: 14,
          color: PixelColors.red,
        ),
        filled: true,
        fillColor: PixelColors.background,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        enabledBorder: _border(PixelColors.border),
        focusedBorder: _border(PixelColors.gold),
        errorBorder: _border(PixelColors.red),
        focusedErrorBorder: _border(PixelColors.red),
      ),
    );
  }

  InputBorder _border(Color color) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: color, width: 4),
    );
  }
}
