/// [speed] as the app writes it everywhere: "1×", "1.5×", "0.75×".
String speedText(double speed) {
  final short = speed.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), '');
  return '$short×';
}
