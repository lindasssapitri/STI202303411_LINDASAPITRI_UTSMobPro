// lib/screens/add_entry_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:image_picker/image_picker.dart'; // image_picker
import 'package:intl/intl.dart'; // format tanggal/waktu
import '../models/journal_entry.dart';
class AddEntryScreen extends StatefulWidget {
  final Function(JournalEntry) onSave;
  const AddEntryScreen({super.key, required this.onSave});

  @override
  State<AddEntryScreen> createState() => _AddEntryScreenState();
}

class _AddEntryScreenState extends State<AddEntryScreen> {
  final _activityController = TextEditingController(); // TextField
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  File? _imageFile;
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  // DatePicker
  void _presentDatePicker() async {
    final now = DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: now,
    );
    if (pickedDate != null) {
      setState(() => _selectedDate = pickedDate);
    }
  }

  // TimePicker
  void _presentTimePicker() async {
    final now = TimeOfDay.now();
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? now,
    );
    if (pickedTime != null) {
      setState(() => _selectedTime = pickedTime);
    }
  }

  void _submitData() async {
    // Validasi input
    if (_activityController.text.isEmpty || _selectedDate == null || _selectedTime == null) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Input Tidak Lengkap'),
          content: const Text('Pastikan Anda sudah mengisi kegiatan, memilih tanggal, dan waktu.'),
          actions: [
            TextButton(
              child: const Text('OK'),
              onPressed: () => Navigator.of(ctx).pop(),
            ),
          ],
        ),
      );
      return;
    }
    final DateTime finalDateTime = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    String? permanentPath;
    if (_imageFile != null) {
      final dir = await getApplicationDocumentsDirectory();
      // Buat nama file unik
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
      final newPath = '${dir.path}/$fileName';
      final newFile = await _imageFile!.copy(newPath);
      permanentPath = newFile.path;
    }

    final newEntry = JournalEntry(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      activity: _activityController.text,
      dateTime: finalDateTime, // Gunakan variabel yang sudah digabung
      photoPath: permanentPath,
    );

    //callback onSave (dari widget parent)
    await widget.onSave(newEntry);

    if (!mounted) return;

    // SnackBar
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Catatan berhasil disimpan!'),
        duration: Duration(seconds: 2),
      ),
    );

    // Tutup halaman AddEntryScreen
    Navigator.of(context).pop();
  }

  // Tambahkan dispose untuk membersihkan controller
  @override
  void dispose() {
    _activityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // SafeArea
    return SafeArea(
      child: SingleChildScrollView(
        child: Padding(
          //  Padding
          padding: const EdgeInsets.all(16.0),
          // Column
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // TextField
              TextField(
                controller: _activityController,
                decoration: const InputDecoration(
                  labelText: 'Kegiatan Hari Ini',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 16),

              // Date Picker Row
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _selectedDate == null
                          ? 'Belum pilih tanggal'
                          : 'Tanggal: ${DateFormat('dd MMMM yyyy').format(_selectedDate!)}',
                    ),
                  ),
                  TextButton(
                    onPressed: _presentDatePicker,
                    child: const Text('Pilih Tanggal'),
                  ),
                ],
              ),

              // Time Picker Row
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _selectedTime == null
                          ? 'Belum pilih waktu'
                          : 'Waktu: ${_selectedTime!.format(context)}',
                    ),
                  ),
                  TextButton(
                    onPressed: _presentTimePicker,
                    child: const Text('Pilih Waktu'),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              ElevatedButton.icon(
                onPressed: _pickImage,
                icon: const Icon(Icons.photo_library),
                label: const Text('Pilih Foto dari Galeri'),
              ),

              const SizedBox(height: 10),

              //  Preview  AnimatedSwitcher
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (child, animation) {
                  return FadeTransition(opacity: animation, child: child);
                },
                child: _imageFile != null
                // Container
                    ? Container(
                  key: ValueKey(_imageFile!.path), // Key penting u/ switcher
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(_imageFile!, fit: BoxFit.cover),
                  ),
                )
                    : Container(
                  key: const ValueKey('no-image'), // Key penting u/ switcher
                  height: 100,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  // Alignment
                  alignment: Alignment.center,
                  child: const Text('Tidak ada foto dipilih'),
                ),
              ),

              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _submitData,
                icon: const Icon(Icons.save),
                label: const Text('Simpan Catatan'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}