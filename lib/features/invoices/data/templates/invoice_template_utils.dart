import 'package:material_ui/material_ui.dart';

/// تحويل Color إلى hex string (مشترك بين جميع قوالب الفواتير)
String invoiceTemplateColorToHex(Color color) {
  final argb = color.toARGB32();
  return '#${argb.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
}
