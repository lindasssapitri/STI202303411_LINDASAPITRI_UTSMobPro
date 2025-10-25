// lib/data/file_manager.dart
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../models/journal_entry.dart';

class FileManager {
  // 1. Dapatkan path file
  Future<String> get _localPath async {
    final directory = await getApplicationDocumentsDirectory(); // path_provider
    return directory.path;
  }

  Future<File> get _localFile async {
    final path = await _localPath;
    return File('$path/journal_data.json');
  }

  // 2. Tulis data ke file (Penyimpanan Permanen)
  Future<File> writeEntries(List<JournalEntry> entries) async {
    final file = await _localFile;
    final jsonString = json.encode(entries.map((e) => e.toJson()).toList());

    // Tulis String ke file menggunakan dart:io
    return file.writeAsString(jsonString);
  }

  // 3. Baca data dari file (Data harus muncul kembali saat dibuka ulang - Butir 4.c)
  Future<List<JournalEntry>> readEntries() async {
    try {
      final file = await _localFile;
      final contents = await file.readAsString();
      final List<dynamic> jsonList = json.decode(contents);
      return jsonList.map((json) => JournalEntry.fromJson(json)).toList();

    } catch (e) {
      // Jika file belum ada atau ada error, kembalikan List kosong
      return [];
    }
  }
}