import 'package:flutter/material.dart';

// Extension for LinearProgressIndicator
extension WidgetExtensions on Widget {
  Widget expanded() => Expanded(child: this);
}