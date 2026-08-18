import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:progetto_liste/screens/home_screen.dart';

class StorageService {
  static const String _boxName = 'le_mie_liste';
  static const String _listsKey = 'lists';

  // ==========================================================
  // INIZIALIZZAZIONE
  // ==========================================================

  static Future<void> init() async {
    await Hive.initFlutter();

    if (!Hive.isBoxOpen(_boxName)) {
      await Hive.openBox<String>(_boxName);
    }
  }

  // ==========================================================
  // BOX
  // ==========================================================

  static Box<String> get _box {
    return Hive.box<String>(_boxName);
  }

  // ==========================================================
  // CARICA LE LISTE
  // ==========================================================

  static List<ListEntry> loadLists() {
    final String? data = _box.get(_listsKey);

    if (data == null || data.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(data);

      if (decoded is! List) {
        return [];
      }

      return decoded
          .map(
            (item) => ListEntry.fromMap(Map<String, dynamic>.from(item as Map)),
          )
          .toList();
    } catch (e) {
      debugPrint('Errore caricamento liste: $e');
      return [];
    }
  }

  // ==========================================================
  // SALVA LE LISTE
  // ==========================================================

  static Future<void> saveLists(List<ListEntry> lists) async {
    final data = lists.map((list) => list.toMap()).toList();

    await _box.put(_listsKey, jsonEncode(data));
  }

  // ==========================================================
  // CANCELLA TUTTO
  // ==========================================================

  static Future<void> clear() async {
    await _box.delete(_listsKey);
  }
}
