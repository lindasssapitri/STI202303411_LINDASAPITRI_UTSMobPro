// lib/screens/gallery_screen.dart
import 'dart:io'; // Pastikan ini ada
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/journal_entry.dart';

class GalleryScreen extends StatelessWidget {
  final List<JournalEntry> entries;
  const GalleryScreen({super.key, required this.entries});

  @override
  Widget build(BuildContext context) {
    final photoEntries = entries.where((e) {
      if (e.photoPath == null) {
        return false;
      }
      // Cek apakah file benar-benar ada di disk
      return File(e.photoPath!).existsSync();
    }).toList();

    if (photoEntries.isEmpty) {
      return const Center(child: Text('Belum ada foto yang disimpan.'));
    }

    return GridView.builder(
      padding: const EdgeInsets.all(10),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: photoEntries.length, // Menggunakan List yang sudah difilter
      itemBuilder: (ctx, index) {
        final entry = photoEntries[index];
        return ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // 1. Gambar
              Image.file(
                File(entry.photoPath!),
                fit: BoxFit.cover,
              ),

              // 2. Overlay Tanggal di bawah
              // Alignment
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  // Container
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
                  color: Colors.black.withAlpha(153),
                  child: Text(
                    // Format: 25/10/2025
                    DateFormat('dd/MM/yyyy').format(entry.dateTime),
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}