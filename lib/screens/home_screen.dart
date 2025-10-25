// lib/screens/home_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import '../models/journal_entry.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatelessWidget {
  final List<JournalEntry> entries;
  final Function(String) onDelete;
  final Function(JournalEntry) onEdit;

  const HomeScreen({
    super.key,
    required this.entries,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    // Tampilkan pesan jika List kosong
    if (entries.isEmpty) {
      return const Center(child: Text('Belum ada catatan jurnal.'));
    }

    // Buat salinan list agar tidak mengubah list aslinya (best practice)
    final sortedEntries = List<JournalEntry>.from(entries);
    sortedEntries.sort((a, b) => b.dateTime.compareTo(a.dateTime));

    // ListView.builder untuk daftar catatan
    return SafeArea(
      // SafeArea
      child: ListView.builder(
        padding: const EdgeInsets.all(8), // Padding
        itemCount: sortedEntries.length, // Gunakan list yg sudah diurutkan
        itemBuilder: (ctx, index) {
          final entry = sortedEntries[index]; // Ambil dari list yg urut
          return Card(
            elevation: 3,
            margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 5),
            child: Container(
              // Container
              padding: const EdgeInsets.all(10),
              child: Row(
                // Row
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  //  Container & Alignment/Padding
                  Container(
                    width: 60,
                    height: 60,
                    margin: const EdgeInsets.only(right: 15),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    // Tampilkan gambar jika ada, jika tidak, tampilkan ikon
                    child: entry.photoPath != null &&
                        File(entry.photoPath!).existsSync()
                        ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        File(entry.photoPath!),
                        fit: BoxFit.cover,
                      ),
                    )
                        : const Icon(Icons.notes, color: Colors.grey),
                  ),

                  // Detail
                  Expanded(
                    child: Column(
                      // Column
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          entry.activity,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 5),

                        Text(
                          // Format: Senin, 25 Oktober 2025
                          DateFormat('EEEE, dd MMMM yyyy').format(entry.dateTime),
                          style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                        ),
                        Text(
                          // Format: 14:30
                          'Waktu: ${DateFormat('HH:mm').format(entry.dateTime)}',
                          style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                        ),
                      ],
                    ),
                  ),

                  // PopupMenuButton untuk Edit/Hapus
                  PopupMenuButton<String>(
                    onSelected: (String result) {
                      if (result == 'edit') {
                        onEdit(entry);
                      } else if (result == 'delete') {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Hapus Catatan'),
                            content: const Text(
                                'Anda yakin ingin menghapus catatan ini?'),
                            actions: [
                              TextButton(
                                child: const Text('Batal'),
                                onPressed: () => Navigator.of(ctx).pop(),
                              ),
                              TextButton(
                                child: const Text('Hapus'),
                                onPressed: () {
                                  onDelete(entry.id);
                                  Navigator.of(ctx).pop();

                                  // Tampilkan SnackBar setelah hapus
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Catatan berhasil dihapus!'),
                                      duration: Duration(seconds: 2),
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        );
                      }
                    },
                    itemBuilder: (BuildContext context) =>
                    <PopupMenuEntry<String>>[
                      const PopupMenuItem<String>(
                        value: 'edit',
                        child: Row(children: [
                          Icon(Icons.edit, size: 20),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ]),
                      ),
                      const PopupMenuItem<String>(
                        value: 'delete',
                        child: Row(children: [
                          Icon(Icons.delete, size: 20),
                          SizedBox(width: 8),
                          Text('Hapus'),
                        ]),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}