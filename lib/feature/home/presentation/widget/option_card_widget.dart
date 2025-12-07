import 'package:auty_mecanico/core/utils/app_breakpoints.dart';
import 'package:flutter/material.dart';

class OptionCardWidget extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final double? width; 

  const OptionCardWidget({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.width,
  });

  @override
  Widget build(BuildContext context) {
    // 📌 Breakpoints globales
    final screenWidth = MediaQuery.of(context).size.width;
    final bp = AppBreakpoints(screenWidth);

    final responsiveWidth = width ??
        bp.responsive(
          small: screenWidth * 0.38,
          medium: screenWidth * 0.40,
          large: screenWidth * 0.42,
        );

    // 📌 Tamaño de ícono responsivo
    final iconSize = bp.responsive(
      small: 22,
      medium: 28,
      large: 32,
    );

    // 📌 Tamaño de texto responsivo
    final labelFontSize = bp.responsive(
      small: 11,
      medium: 12,
      large: 14,
    );

    // 📌 Padding responsivo
    final paddingVertical = bp.responsive(
      small: 12,
      medium: 16,
      large: 18,
    );

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: responsiveWidth,
        padding: EdgeInsets.symmetric(vertical: paddingVertical),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade300, width: 1.4),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: iconSize,
              color: Colors.grey.shade700,
            ),

            SizedBox(height: bp.responsive(small: 6, medium: 8, large: 10)),

            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: labelFontSize,
                color: Colors.black,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
