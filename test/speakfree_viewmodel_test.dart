import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:speakfree/viewmodels/speakfree_viewmodel.dart';

void main() {
  group('SpeakFreeViewModel - Sentence Builder Logic', () {
    test('buildSpokenSentence returns empty string when queue is empty', () {
      // Arrange
      final viewModel = SpeakFreeViewModel();

      // Act
      final result = viewModel.buildSpokenSentence();

      // Assert
      expect(result, isEmpty);
    });

    test('addCardToSentence adds cards and formats spoken sentence correctly', () {
      // Arrange
      final viewModel = SpeakFreeViewModel();
      final waterCard = viewModel.filteredCards[0]; // 'Saya Mau Minum'
      final momCard = viewModel.filteredCards[5];   // 'Ibu / Pendamping'

      // Act
      viewModel.addCardToSentence(waterCard);
      viewModel.addCardToSentence(momCard);
      final result = viewModel.buildSpokenSentence();

      // Assert
      expect(viewModel.sentenceQueue.length, equals(2));
      expect(result, equals('Saya Mau Minum • Ibu / Pendamping'));
    });

    test('buildSpokenSentence updates output when language changes (ID, EN, DE)', () {
      // Arrange
      final viewModel = SpeakFreeViewModel();
      final waterCard = viewModel.filteredCards[0];
      viewModel.addCardToSentence(waterCard);

      // Act
      viewModel.setLanguage('en');
      final englishSentence = viewModel.buildSpokenSentence();

      viewModel.setLanguage('de');
      final germanSentence = viewModel.buildSpokenSentence();

      // Assert
      expect(englishSentence, equals('I Want Water'));
      expect(germanSentence, equals('Ich möchte Wasser'));
    });

    test('clearSentence removes all cards from the sentence queue', () {
      // Arrange
      final viewModel = SpeakFreeViewModel();
      viewModel.addCardToSentence(viewModel.filteredCards[0]);

      // Act
      viewModel.clearSentence();

      // Assert
      expect(viewModel.sentenceQueue, isEmpty);
      expect(viewModel.buildSpokenSentence(), equals(''));
    });
  });

  group('SpeakFreeViewModel - Caregiver Mode PIN Validation', () {
    test('verifyPin returns true when the correct 4-digit PIN is entered', () {
      // Arrange
      final viewModel = SpeakFreeViewModel();
      const inputPin = '1234';

      // Act
      final isAuthenticated = viewModel.verifyPin(inputPin);

      // Assert
      expect(isAuthenticated, isTrue);
    });

    test('verifyPin returns false when an incorrect or empty PIN is entered', () {
      // Arrange
      final viewModel = SpeakFreeViewModel();

      // Act
      final wrongPinResult = viewModel.verifyPin('9999');
      final emptyPinResult = viewModel.verifyPin('');

      // Assert
      expect(wrongPinResult, isFalse);
      expect(emptyPinResult, isFalse);
    });
  });

  group('SpeakFreeViewModel - Category Filtering & Custom Card Management', () {
    test('selectCategory filters AAC cards matching the selected categoryKey', () {
      // Arrange
      final viewModel = SpeakFreeViewModel();

      // Act
      viewModel.selectCategory('food');

      // Assert
      expect(viewModel.selectedCategoryKey, equals('food'));
      expect(viewModel.filteredCards.length, equals(2));
      expect(
        viewModel.filteredCards.every((card) => card.categoryKey == 'food'),
        isTrue,
      );
    });

    test('addCustomCard inserts a new card at index 0 and deleteCard removes it', () {
      // Arrange
      final viewModel = SpeakFreeViewModel();
      final initialCount = viewModel.filteredCards.length;

      // Act (Create)
      viewModel.addCustomCard(
        label: 'Tolong',
        categoryKey: 'people',
        icon: Icons.pan_tool,
        color: Colors.teal,
      );

      // Assert (Create)
      expect(viewModel.filteredCards.length, equals(initialCount + 1));
      expect(viewModel.filteredCards.first.getLabel('id'), equals('Tolong'));

      // Act (Delete)
      final createdCardId = viewModel.filteredCards.first.id;
      viewModel.deleteCard(createdCardId);

      // Assert (Delete)
      expect(viewModel.filteredCards.length, equals(initialCount));
    });
  });
}