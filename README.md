# SpeakFree — Assistive AAC Mobile Application (MVVM Architecture)

**SpeakFree** is a lightweight Augmentative and Alternative Communication (AAC) Flutter application designed to help non-verbal individuals express daily needs through tap-to-speak visual cards, while enabling caregivers to manage custom vocabulary via a PIN-protected mode.

## MVVM Architecture Overview
This project implements the **Model-View-ViewModel (MVVM)** architectural design pattern using the `provider` state management package to maintain a clean separation of concerns:

- **Model (`lib/models/aac_card_model.dart`):** Defines the `AacCardModel` entity class containing card attributes (`id`, multilingual `labels`, `categoryKey`, `icon`, `color`, and optional `imageBytes` for custom caregiver photos).
- **ViewModel (`lib/viewmodels/speakfree_viewmodel.dart`):** `SpeakFreeViewModel` extends `ChangeNotifier` to manage UI state, language switching (`id`, `en`, `de`), category filtering, sentence strip queues, PIN verification, and full CRUD operations (`addCustomCard`, `filteredCards`, `updateCustomCard`, `deleteCard`), calling `notifyListeners()` whenever data changes.
- **View (`lib/views/`):** Consists of `HomeScreen` (Tap-to-Speak communication interface), `PinScreen` (4-digit caregiver authentication), and `AddCardScreen` (Caregiver Mode for creating, updating, and deleting cards). Views listen reactively to `SpeakFreeViewModel` using `Provider` and `Consumer` widgets without holding business logic.

## Unit & Widget Testing (AFL 3)
To ensure core business logic and UI interactions work reliably in isolation, automated tests are implemented inside the `test/` directory using `flutter_test` following the **Arrange – Act – Assert (AAA)** pattern:

- **Unit Tests (`test/speakfree_viewmodel_test.dart`):**
    1. **Sentence Builder Logic (`addCardToSentence`, `buildSpokenSentence`, `setLanguage`, `clearSentence`):** Verifies that tapped AAC cards are queued in order, formatted with `•` separators, dynamically translated across supported languages (`id`, `en`, `de`), and cleared properly.
    2. **Caregiver Mode PIN Validation (`verifyPin`):** Verifies access control by confirming the valid 4-digit PIN (`1234`) returns `true`, while incorrect or empty inputs return `false`.
    3. **Category Filtering & Card CRUD (`selectCategory`, `filteredCards`, `addCustomCard`, `deleteCard`):** Confirms cards filter accurately by `categoryKey` and custom caregiver cards can be created and deleted without side effects.
- **Widget Tests (`test/widget_test.dart`):**
    - **Caregiver PIN Screen (`PinScreen`):** Simulates text input (`tester.enterText`) and button taps (`tester.tap`) to verify that an invalid PIN triggers the validation error message (`Incorrect PIN. Hint: try 1234`), while entering `1234` navigates via `GoRouter` to `/caregiver`.

## How to Run the Application & Tests
1. Ensure the **Flutter SDK** is installed on your machine.
2. Clone this repository:
   ```bash
   git clone <your-repository-url>
   cd speakfree
   ```
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Run unit and widget tests:
   ```bash
   flutter test
   ```
5. Run the application on an emulator, desktop, or connected device:
   ```bash
   flutter run
   ```
   *(Default Caregiver Mode PIN: `1234`)*

## Reflection
Through this assignment, I gained practical experience applying the MVVM architectural design pattern in Flutter using the `provider` state management package. Separating the codebase into Model, ViewModel, and View layers made the project structure significantly cleaner and easier to trace compared to placing business logic directly inside stateful widgets. Implementing full CRUD operations inside `SpeakFreeViewModel` and exposing them through `ChangeNotifier` demonstrated how `Provider` and `Consumer` widgets automatically synchronize state across multiple screens—such as reflecting newly added, edited, or deleted cards from Caregiver Mode immediately on the main communication grid. One challenge I faced was managing reactive updates seamlessly between the primary user's multilingual communication screen and the PIN-protected caregiver management screen while keeping navigation clean with `go_router`. Overcoming this reinforced how loose coupling in MVVM improves maintainability and prepares the app for future backend and local database integration.