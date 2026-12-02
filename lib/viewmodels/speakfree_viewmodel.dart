import 'package:flutter/material.dart';
import '../models/aac_card_model.dart';
import 'dart:typed_data';

class SpeakFreeViewModel extends ChangeNotifier {
  final String _correctPin = '1234';

  // Bahasa aktif: 'id' (Indonesia), 'en' (English), 'de' (Deutsch)
  String _currentLanguage = 'id';
  String get currentLanguage => _currentLanguage;

  void setLanguage(String langCode) {
    _currentLanguage = langCode;
    notifyListeners();
  }

  // Kamus teks UI statis untuk 3 bahasa
  String tr(String key) {
    const dictionary = {
      'id': {
        'emergency_btn': 'DARURAT / BUTUH BANTUAN',
        'emergency_msg': 'DARURAT! Saya butuh bantuan sekarang!',
        'sentence_hint': 'Ketuk kartu di bawah untuk menyusun kalimat...',
        'speak_btn': 'Bicara',
        'tts_prefix': 'Suara TTS',
        'caregiver': 'Pendamping',
        'cat_all': 'Semua',
        'cat_food': 'Makan & Minum',
        'cat_feelings': 'Perasaan',
        'cat_health': 'Kesehatan & Sakit',
        'cat_people': 'Orang',
      },
      'en': {
        'emergency_btn': 'EMERGENCY / HELP',
        'emergency_msg': 'EMERGENCY! I need help right now!',
        'sentence_hint': 'Tap cards below to build a sentence...',
        'speak_btn': 'Speak',
        'tts_prefix': 'TTS Speaking',
        'caregiver': 'Caregiver',
        'cat_all': 'All',
        'cat_food': 'Food & Drink',
        'cat_feelings': 'Feelings',
        'cat_health': 'Health & Pain',
        'cat_people': 'People',
      },
      'de': {
        'emergency_btn': 'NOTFALL / HILFE',
        'emergency_msg': 'NOTFALL! Ich brauche sofort Hilfe!',
        'sentence_hint': 'Tippe unten auf Karten für einen Satz...',
        'speak_btn': 'Sprechen',
        'tts_prefix': 'TTS Sprachausgabe',
        'caregiver': 'Betreuer',
        'cat_all': 'Alle',
        'cat_food': 'Essen & Trinken',
        'cat_feelings': 'Gefühle',
        'cat_health': 'Gesundheit & Schmerz',
        'cat_people': 'Personen',
      },
    };
    return dictionary[_currentLanguage]?[key] ?? key;
  }

  final List<String> categoryKeys = [
    'all',
    'food',
    'feelings',
    'health',
    'people',
  ];

  String getCategoryLabel(String key) => tr('cat_$key');

  String _selectedCategoryKey = 'all';
  String get selectedCategoryKey => _selectedCategoryKey;

  final List<AacCardModel> _sentenceQueue = [];
  List<AacCardModel> get sentenceQueue => List.unmodifiable(_sentenceQueue);

  final List<AacCardModel> _cards = [
    AacCardModel(
      id: '1',
      labels: {
        'id': 'Saya Mau Minum',
        'en': 'I Want Water',
        'de': 'Ich möchte Wasser',
      },
      categoryKey: 'food',
      icon: Icons.local_drink,
      color: Colors.blue.shade700,
    ),
    AacCardModel(
      id: '2',
      labels: {
        'id': 'Lapar / Makan',
        'en': 'Hungry / Eat',
        'de': 'Hungrig / Essen',
      },
      categoryKey: 'food',
      icon: Icons.restaurant,
      color: Colors.orange.shade800,
    ),
    AacCardModel(
      id: '3',
      labels: {
        'id': 'Senang',
        'en': 'Happy',
        'de': 'Glücklich',
      },
      categoryKey: 'feelings',
      icon: Icons.sentiment_very_satisfied,
      color: Colors.green.shade700,
    ),
    AacCardModel(
      id: '4',
      labels: {
        'id': 'Lelah / Tidur',
        'en': 'Tired / Sleep',
        'de': 'Müde / Schlafen',
      },
      categoryKey: 'feelings',
      icon: Icons.bedtime,
      color: Colors.indigo.shade600,
    ),
    AacCardModel(
      id: '5',
      labels: {
        'id': 'Terasa Sakit',
        'en': 'It Hurts',
        'de': 'Es tut weh',
      },
      categoryKey: 'health',
      icon: Icons.healing,
      color: Colors.red.shade700,
    ),
    AacCardModel(
      id: '6',
      labels: {
        'id': 'Ibu / Pendamping',
        'en': 'Mom / Caregiver',
        'de': 'Mama / Betreuer',
      },
      categoryKey: 'people',
      icon: Icons.favorite,
      color: Colors.purple.shade700,
    ),
  ];

  List<AacCardModel> get filteredCards {
    if (_selectedCategoryKey == 'all') return _cards;
    return _cards.where((c) => c.categoryKey == _selectedCategoryKey).toList();
  }

  void selectCategory(String categoryKey) {
    _selectedCategoryKey = categoryKey;
    notifyListeners();
  }

  void addCardToSentence(AacCardModel card) {
    _sentenceQueue.add(card);
    notifyListeners();
  }

  void clearSentence() {
    _sentenceQueue.clear();
    notifyListeners();
  }

  String buildSpokenSentence() {
    if (_sentenceQueue.isEmpty) return '';
    return _sentenceQueue.map((c) => c.getLabel(_currentLanguage)).join(' • ');
  }

  bool verifyPin(String inputPin) {
    return inputPin == _correctPin;
  }

  void addCustomCard({
    required String label,
    required String categoryKey,
    required IconData icon,
    required Color color,
    Uint8List? imageBytes,
  }) {
    final newCard = AacCardModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      labels: {
        'id': label,
        'en': label,
        'de': label,
      },
      categoryKey: categoryKey,
      icon: icon,
      color: color,
      imageBytes: imageBytes,
    );
    _cards.insert(0, newCard);
    notifyListeners();
  }
  void updateCustomCard({
    required String id,
    required String newLabel,
    required String newCategoryKey,
  }) {
    final index = _cards.indexWhere((c) => c.id == id);
    if (index != -1) {
      final old = _cards[index];
      _cards[index] = AacCardModel(
        id: old.id,
        labels: {'id': newLabel, 'en': newLabel, 'de': newLabel},
        categoryKey: newCategoryKey,
        icon: old.icon,
        color: old.color,
        imageBytes: old.imageBytes,
      );
      notifyListeners();
    }
  }

  // DELETE: Menghapus kartu berdasarkan ID
  void deleteCard(String id) {
    _cards.removeWhere((c) => c.id == id);
    notifyListeners();
  }
}