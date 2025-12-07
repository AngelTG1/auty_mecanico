import 'package:flutter/material.dart';

class AppBreakpoints {
  final double width;

  AppBreakpoints(this.width);

  // teléfonos muy pequeños
  bool get isSmall => width <= 330;

  // teléfonos estándar
  bool get isMedium => width > 330 && width <= 420;

  // teléfonos grandes / tablets
  bool get isLarge => width > 420;

  // Tamaño flexible para usar directamente
  double responsive({
    required double small,
    required double medium,
    required double large,
  }) {
    if (isSmall) return small;
    if (isMedium) return medium;
    return large;
  }
}
