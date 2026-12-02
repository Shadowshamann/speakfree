import 'dart:typed_data';
import 'package:flutter/material.dart';

class AacCardModel {
  final String id;
  final Map<String, String> labels; // 'id', 'en', 'de'
  final String categoryKey; // 'food', 'feelings', 'health', 'people'
  final IconData icon;
  final Color color;
  final Uint8List? imageBytes; // Foto upload dari Caregiver

  AacCardModel({
    required this.id,
    required this.labels,
    required this.categoryKey,
    required this.icon,
    required this.color,
    this.imageBytes,
  });

  String getLabel(String langCode) {
    return labels[langCode] ?? labels['id'] ?? '';
  }
}