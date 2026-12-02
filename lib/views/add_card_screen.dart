import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/aac_card_model.dart';
import '../viewmodels/speakfree_viewmodel.dart';

class AddCardScreen extends StatefulWidget {
  const AddCardScreen({super.key});

  @override
  State<AddCardScreen> createState() => _AddCardScreenState();
}

class _AddCardScreenState extends State<AddCardScreen> {
  final _formKey = GlobalKey<FormState>();
  final _labelController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  String _selectedCategoryKey = 'food';
  IconData _selectedIcon = Icons.star;
  Color _selectedColor = Colors.teal.shade700;
  Uint8List? _selectedImageBytes;

  final Map<String, String> _categoryOptions = {
    'food': 'Makan & Minum (Food & Drink)',
    'feelings': 'Perasaan (Feelings)',
    'health': 'Kesehatan & Sakit (Health)',
    'people': 'Orang / Keluarga (People)',
  };

  final Map<String, IconData> _iconOptions = {
    'Bintang / Favorit': Icons.star,
    'Makanan / Camilan': Icons.fastfood,
    'Minuman': Icons.local_cafe,
    'Obat / Sakit': Icons.medical_services,
    'Keluarga / Orang': Icons.person,
    'Hewan Peliharaan': Icons.pets,
    'Rumah / Istirahat': Icons.home,
  };

  final Map<String, Color> _colorOptions = {
    'Teal': Colors.teal.shade700,
    'Biru': Colors.blue.shade700,
    'Oranye': Colors.orange.shade800,
    'Merah': Colors.red.shade700,
    'Ungu': Colors.purple.shade700,
  };

  @override
  void dispose() {
    _labelController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 600,
      maxHeight: 600,
      imageQuality: 85,
    );

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();
      setState(() {
        _selectedImageBytes = bytes;
      });
    }
  }

  void _saveCard() {
    if (_formKey.currentState!.validate()) {
      context.read<SpeakFreeViewModel>().addCustomCard(
        label: _labelController.text.trim(),
        categoryKey: _selectedCategoryKey,
        icon: _selectedIcon,
        color: _selectedColor,
        imageBytes: _selectedImageBytes,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kartu AAC baru berhasil ditambahkan!')),
      );
      context.pop();
    }
  }

  // Dialog untuk UPDATE kartu
  void _showEditDialog(BuildContext context, SpeakFreeViewModel vm, AacCardModel card) {
    final editController = TextEditingController(text: card.getLabel(vm.currentLanguage));
    String editCategory = card.categoryKey;

    showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit Kartu AAC'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: editController,
                decoration: const InputDecoration(labelText: 'Teks Kartu Baru'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: editCategory,
                decoration: const InputDecoration(labelText: 'Kategori'),
                items: _categoryOptions.entries
                    .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                    .toList(),
                onChanged: (val) {
                  if (val != null) setDialogState(() => editCategory = val);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogCtx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                if (editController.text.trim().isEmpty) return;
                vm.updateCustomCard(
                  id: card.id,
                  newLabel: editController.text.trim(),
                  newCategoryKey: editCategory,
                );
                Navigator.pop(dialogCtx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Kartu berhasil diperbarui!')),
                );
              },
              child: const Text('Simpan Perubahan'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mode Caregiver — Kelola Kartu'),
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'Buat Kartu Komunikasi Baru',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // Area Upload Foto Real
                  GestureDetector(
                    onTap: _pickImage,
                    child: Container(
                      height: 170,
                      decoration: BoxDecoration(
                        color: Colors.teal.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _selectedColor,
                          width: 2.5,
                        ),
                      ),
                      child: _selectedImageBytes != null
                          ? Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(13),
                            child: Image.memory(
                              _selectedImageBytes!,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: CircleAvatar(
                              backgroundColor: Colors.black54,
                              child: IconButton(
                                tooltip: 'Hapus Foto',
                                icon: const Icon(Icons.close, color: Colors.white),
                                onPressed: () {
                                  setState(() => _selectedImageBytes = null);
                                },
                              ),
                            ),
                          ),
                        ],
                      )
                          : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_a_photo, size: 46, color: Colors.teal.shade700),
                          const SizedBox(height: 8),
                          const Text(
                            'Klik untuk Upload Foto (Opsional)',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Contoh: Foto keluarga, makanan favorit, atau peliharaan',
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  TextFormField(
                    controller: _labelController,
                    decoration: InputDecoration(
                      labelText: 'Teks Kartu / Kata yang Diucapkan',
                      hintText: 'Contoh: Mama, Nasi Goreng, Kucing Mochi',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Silakan masukkan kata atau frasa untuk kartu';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  DropdownButtonFormField<String>(
                    initialValue: _selectedCategoryKey,
                    decoration: InputDecoration(
                      labelText: 'Kategori',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: _categoryOptions.entries
                        .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedCategoryKey = val);
                    },
                  ),
                  const SizedBox(height: 16),

                  if (_selectedImageBytes == null) ...[
                    DropdownButtonFormField<IconData>(
                      initialValue: _selectedIcon,
                      decoration: InputDecoration(
                        labelText: 'Ikon Simbol (Jika tidak upload foto)',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      items: _iconOptions.entries
                          .map(
                            (entry) => DropdownMenuItem(
                          value: entry.value,
                          child: Row(
                            children: [
                              Icon(entry.value, color: _selectedColor),
                              const SizedBox(width: 10),
                              Text(entry.key),
                            ],
                          ),
                        ),
                      )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedIcon = val);
                      },
                    ),
                    const SizedBox(height: 16),
                  ],

                  DropdownButtonFormField<Color>(
                    initialValue: _selectedColor,
                    decoration: InputDecoration(
                      labelText: 'Warna Bingkai Kontras Tinggi',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    items: _colorOptions.entries
                        .map(
                          (entry) => DropdownMenuItem(
                        value: entry.value,
                        child: Row(
                          children: [
                            CircleAvatar(backgroundColor: entry.value, radius: 10),
                            const SizedBox(width: 10),
                            Text(entry.key),
                          ],
                        ),
                      ),
                    )
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setState(() => _selectedColor = val);
                    },
                  ),
                  const SizedBox(height: 24),

                  SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.teal.shade700,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _saveCard,
                      icon: const Icon(Icons.save),
                      label: const Text('Simpan Kartu ke Layar', style: TextStyle(fontSize: 16)),
                    ),
                  ),
                ],
              ),
            ),

            const Divider(height: 40, thickness: 1.5),

            // Daftar Kartu untuk UPDATE & DELETE (Consumer Provider)
            const Text(
              'Daftar Kartu Aktif (Edit / Hapus)',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Consumer<SpeakFreeViewModel>(
              builder: (context, vm, _) {
                final cards = vm.filteredCards;
                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: cards.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final card = cards[index];
                    return Card(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: card.color,
                          child: Icon(card.icon, color: Colors.white),
                        ),
                        title: Text(card.getLabel(vm.currentLanguage)),
                        subtitle: Text('Kategori: ${card.categoryKey}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: 'Edit Kartu',
                              icon: const Icon(Icons.edit, color: Colors.blue),
                              onPressed: () => _showEditDialog(context, vm, card),
                            ),
                            IconButton(
                              tooltip: 'Hapus Kartu',
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () {
                                vm.deleteCard(card.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Kartu dihapus')),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}