// Color extractor — Interfaccia + implementazione (ISP + DIP)
import 'dart:ui';

abstract interface class ColorExtractor {
  Future<Color> dominantColor(Uri imageUrl);
}
