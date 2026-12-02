import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../viewmodels/speakfree_viewmodel.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _showAudioFeedback(
      BuildContext context,
      String prefix,
      String message, {
        bool isEmergency = false,
      }) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: isEmergency ? Colors.red.shade900 : Colors.teal.shade800,
        duration: const Duration(seconds: 2),
        content: Row(
          children: [
            const Icon(Icons.volume_up, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '$prefix: "$message"',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<SpeakFreeViewModel>();

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text(
          'SpeakFree AAC',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
        actions: [
          // Pemilih 3 Bahasa: ID | EN | DE
          PopupMenuButton<String>(
            tooltip: 'Pilih Bahasa / Language / Sprache',
            onSelected: (lang) => vm.setLanguage(lang),
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'id', child: Text('🇮🇩 Indonesia (ID)')),
              PopupMenuItem(value: 'en', child: Text('🇬🇧 English (EN)')),
              PopupMenuItem(value: 'de', child: Text('🇩🇪 Deutsch (DE)')),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.teal.shade900,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.language, size: 18, color: Colors.white),
                  const SizedBox(width: 4),
                  Text(
                    vm.currentLanguage.toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton.icon(
            onPressed: () => context.push('/pin'),
            icon: const Icon(Icons.lock_outline, color: Colors.white),
            label: Text(
              vm.tr('caregiver'),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            // 1. Quick-Access Emergency Button
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade700,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () => _showAudioFeedback(
                  context,
                  vm.tr('tts_prefix'),
                  vm.tr('emergency_msg'),
                  isEmergency: true,
                ),
                icon: const Icon(Icons.warning_amber_rounded, size: 28),
                label: Text(
                  vm.tr('emergency_btn'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // 2. Sentence Strip / Top Bar
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.teal.shade300, width: 2),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44,
                      child: vm.sentenceQueue.isEmpty
                          ? Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          vm.tr('sentence_hint'),
                          style: const TextStyle(color: Colors.grey, fontSize: 15),
                        ),
                      )
                          : ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: vm.sentenceQueue.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 6),
                        itemBuilder: (context, index) {
                          final item = vm.sentenceQueue[index];
                          return Chip(
                            backgroundColor: item.color.withValues(alpha: 0.15),
                            label: Text(
                              item.getLabel(vm.currentLanguage),
                              style: TextStyle(
                                color: item.color,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Clear',
                    onPressed: vm.sentenceQueue.isEmpty ? null : vm.clearSentence,
                    icon: const Icon(Icons.backspace_outlined, color: Colors.red),
                  ),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal.shade700,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: vm.sentenceQueue.isEmpty
                        ? null
                        : () => _showAudioFeedback(
                      context,
                      vm.tr('tts_prefix'),
                      vm.buildSpokenSentence(),
                    ),
                    icon: const Icon(Icons.play_arrow),
                    label: Text(vm.tr('speak_btn')),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // 3. Category Tabs
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: vm.categoryKeys.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final catKey = vm.categoryKeys[index];
                  final isSelected = vm.selectedCategoryKey == catKey;
                  return ChoiceChip(
                    label: Text(vm.getCategoryLabel(catKey)),
                    selected: isSelected,
                    selectedColor: Colors.teal.shade700,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.bold,
                    ),
                    onSelected: (_) => vm.selectCategory(catKey),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),

            // 4. Tap-to-Speak Visual Grid
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.15,
                ),
                itemCount: vm.filteredCards.length,
                itemBuilder: (context, index) {
                  final card = vm.filteredCards[index];
                  final cardText = card.getLabel(vm.currentLanguage);
                  return InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () {
                      vm.addCardToSentence(card);
                      _showAudioFeedback(context, vm.tr('tts_prefix'), cardText);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: card.color, width: 3),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.06),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (card.imageBytes != null)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(10, 10, 10, 4),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: Image.memory(
                                    card.imageBytes!,
                                    width: double.infinity,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                            )
                          else ...[
                            const Spacer(),
                            Icon(card.icon, size: 54, color: card.color),
                            const SizedBox(height: 8),
                          ],
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 4, 8, 10),
                            child: Text(
                              cardText,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Colors.black87,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}