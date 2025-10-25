// lib/models/journal_entry.dart
class JournalEntry {
  final String id;
  final String activity;
  final DateTime dateTime;
  final String? photoPath; // Path ke file foto

  JournalEntry({
    required this.id,
    required this.activity,
    required this.dateTime,
    this.photoPath,
  });

  // Method untuk mengubah objek menjadi Map (JSON)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'activity': activity,
      'dateTime': dateTime.toIso8601String(),
      'photoPath': photoPath,
    };
  }

  // Factory constructor untuk membuat objek dari Map (JSON)
  factory JournalEntry.fromJson(Map<String, dynamic> json) {
    return JournalEntry(
      id: json['id'] as String,
      activity: json['activity'] as String,
      dateTime: DateTime.parse(json['dateTime'] as String),
      photoPath: json['photoPath'] as String?,
    );
  }
}