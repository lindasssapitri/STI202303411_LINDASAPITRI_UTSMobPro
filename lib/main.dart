// lib/main.dart

import 'package:flutter/material.dart';
import 'models/journal_entry.dart';
import 'screens/home_screen.dart';
import 'screens/add_entry_screen.dart';
import 'screens/gallery_screen.dart';
import 'data/file_manager.dart'; // Import FileManager

void main() => runApp(const PersonalJournalApp());

class PersonalJournalApp extends StatelessWidget {
  const PersonalJournalApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Personal Journal',
      theme: ThemeData(primarySwatch: Colors.indigo),
      // MENGHAPUS 'initialRoute' DAN BLOK 'routes' yang menyebabkan error
      // dan GANTI dengan parameter 'home'
      home: const MainAppWrapper(),
    );
  }
}

// -----------------------------------------------------------------------------

// Wrapper untuk Navigasi Utama (BottomNavigationBar/TabBar)
class MainAppWrapper extends StatefulWidget {
  const MainAppWrapper({super.key});

  @override
  State<MainAppWrapper> createState() => _MainAppWrapperState();
}

class _MainAppWrapperState extends State<MainAppWrapper> {
  int _selectedIndex = 0;
  List<JournalEntry> _entries = []; // List untuk Penyimpanan Sementara
  final FileManager _fileManager = FileManager();

  // Load data dari file saat aplikasi pertama kali dibuka
  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  void _loadEntries() async {
    final loadedEntries = await _fileManager.readEntries();
    setState(() {
      _entries = loadedEntries;
    });
  }

  // Fungsi untuk menyimpan catatan baru
  void _saveEntries(JournalEntry newEntry) {
    setState(() {
      _entries.add(newEntry);
    });
    // Simpan ke File Permanen
    _fileManager.writeEntries(_entries);

    // Tampilkan SnackBar sebagai feedback
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Catatan berhasil disimpan!')),
    );

    // Kembali ke Home setelah simpan
    _onItemTapped(0);
  }

  // Fungsi untuk menghapus catatan
  void _deleteEntry(String id) {
    setState(() {
      _entries.removeWhere((entry) => entry.id == id);
    });
    _fileManager.writeEntries(_entries); // Update file permanen
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Catatan berhasil dihapus!')),
    );
  }

  // Fungsi untuk mengedit catatan (Perlu implementasi lengkap di HomeScreen/EditScreen)
  void _editEntry(JournalEntry updatedEntry) {
    int index = _entries.indexWhere((e) => e.id == updatedEntry.id);
    if (index != -1) {
      setState(() {
        _entries[index] = updatedEntry;
      });
      _fileManager.writeEntries(_entries); // Update file permanen
    }
  }

  // Definisikan daftar halaman (screens) di sini
  List<Widget> get _screens => [
    // Home (Daftar Catatan) - Melewatkan data dan fungsi aksi
    HomeScreen(entries: _entries, onDelete: _deleteEntry, onEdit: _editEntry),
    // Tambah Catatan - Melewatkan fungsi onSave
    AddEntryScreen(onSave: _saveEntries),
    // Galeri - Melewatkan data
    GalleryScreen(entries: _entries),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Personal Journal'), // AppBar Judul
        actions: [
          // Ikon Menu - Contoh: Refresh data
          IconButton(onPressed: _loadEntries, icon: const Icon(Icons.refresh))
        ],
      ),
      // Tampilkan screen yang sesuai dengan index BottomNavigationBar
      body: Center(
        child: _screens.elementAt(_selectedIndex),
      ),
      // BottomNavigationBar
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.add), label: 'Tambah Catatan'),
          BottomNavigationBarItem(icon: Icon(Icons.photo_library), label: 'Galeri'),
        ],
      ),
      // FloatingActionButton  Untuk menambah catatan (opsional jika sudah ada di BottomNav)
      floatingActionButton: _selectedIndex == 0 ? FloatingActionButton(
        onPressed: () => _onItemTapped(1), // Pindah ke tab Tambah Catatan
        child: const Icon(Icons.add),
      ) : null,
    );
  }
}