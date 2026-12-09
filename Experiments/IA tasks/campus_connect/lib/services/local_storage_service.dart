import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/note.dart';

class LocalStorageService {
  static const String _rsvpPrefsKey = 'campus_connect_rsvp_ids';
  static const String _notesFileName = 'campus_connect_notes.json';

  // 1. SharedPreferences for RSVP status persistence
  Future<Set<String>> loadRsvpIds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList(_rsvpPrefsKey) ?? [];
      return list.toSet();
    } catch (e) {
      debugPrint('Error loading RSVP IDs from SharedPreferences: $e');
      return {};
    }
  }

  Future<void> saveRsvpIds(Set<String> rsvpIds) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_rsvpPrefsKey, rsvpIds.toList());
    } catch (e) {
      debugPrint('Error saving RSVP IDs to SharedPreferences: $e');
    }
  }

  // 2. Local JSON file storage for Personal Notes
  Future<File> _getLocalNotesFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/$_notesFileName');
  }

  Future<List<Note>> loadNotesFromJson() async {
    try {
      final file = await _getLocalNotesFile();
      if (!await file.exists()) {
        return [];
      }
      final contents = await file.readAsString();
      if (contents.trim().isEmpty) return [];

      final List<dynamic> decodedList = jsonDecode(contents) as List<dynamic>;
      return decodedList
          .map((item) => Note.fromMap(Map<String, dynamic>.from(item as Map)))
          .toList();
    } catch (e) {
      debugPrint('Error reading notes JSON file: $e');
      return [];
    }
  }

  Future<void> saveNotesToJson(List<Note> notes) async {
    try {
      final file = await _getLocalNotesFile();
      final listMaps = notes.map((note) => note.toMap()).toList();
      final jsonString = jsonEncode(listMaps);
      await file.writeAsString(jsonString);
    } catch (e) {
      debugPrint('Error writing notes JSON file: $e');
    }
  }

  Future<void> clearAllStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_rsvpPrefsKey);
      final file = await _getLocalNotesFile();
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint('Error clearing local storage: $e');
    }
  }
}

