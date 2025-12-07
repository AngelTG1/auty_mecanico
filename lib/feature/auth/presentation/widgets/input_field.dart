import 'package:auty_mecanico/core/utils/app_breakpoints.dart';
import 'package:flutter/material.dart';

class InputField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool obscure;
  final IconData? prefixIcon;
  final IconData? suffixIcon;
  final VoidCallback? onSuffixTap;
  final TextInputType keyboardType;
  final String? errorText;

  const InputField({
    super.key,
    required this.controller,
    required this.label,
    this.obscure = false,
    this.prefixIcon,
    this.suffixIcon,
    this.onSuffixTap,
    this.keyboardType = TextInputType.text,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    // 📌 BREAKPOINTS
    final width = MediaQuery.of(context).size.width;
    final bp = AppBreakpoints(width);

    // 📌 TAMAÑOS ADAPTATIVOS
    final double fontSize = bp.responsive(
      small: 12,
      medium: 14,
      large: 18,
    );

    final double verticalPadding = bp.responsive(
      small: 14,
      medium: 18,
      large: 22,
    );

    final double iconSize = bp.responsive(
      small: 18,
      medium: 22,
      large: 26,
    );

    const textColor = Color(0xFF979797);
    const borderColor = Color(0xFFE1E1E1);
    const focusedColor = Color(0xFF2196F3);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          margin: EdgeInsets.symmetric(
            vertical: bp.responsive(small: 4, medium: 6, large: 8),
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 4,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            obscureText: obscure,
            keyboardType: keyboardType,
            style: TextStyle(
              fontSize: fontSize,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              contentPadding: EdgeInsets.symmetric(
                vertical: verticalPadding,
                horizontal: 12,
              ),
              labelText: label,
              labelStyle: TextStyle(
                color: textColor,
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
              ),
              prefixIcon: prefixIcon != null
                  ? Icon(prefixIcon, color: textColor, size: iconSize)
                  : null,
              suffixIcon: suffixIcon != null
                  ? GestureDetector(
                      onTap: onSuffixTap,
                      child: Icon(suffixIcon, color: textColor, size: iconSize),
                    )
                  : null,
              filled: true,
              fillColor: Colors.white,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: borderColor, width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: focusedColor, width: 2),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: Colors.red),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide:
                    const BorderSide(color: Colors.red, width: 2),
              ),
            ),
          ),
        ),

        // Error message responsivo
        if (errorText != null && errorText!.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(
              left: 10,
              top: bp.responsive(small: 2, medium: 2, large: 4),
            ),
            child: Text(
              errorText!,
              style: TextStyle(
                color: Colors.redAccent,
                fontSize: bp.responsive(small: 11, medium: 12, large: 14),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
      ],
    );
  }
}
