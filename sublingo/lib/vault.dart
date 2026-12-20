import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class KeyVault {
  static const _slot = 'sublingo.gemini.v1';
  final FlutterSecureStorage storage;
  KeyVault([this.storage = const FlutterSecureStorage()]);
  final saved = <String>{};
  bool available = false;
  Future<void> restore() async {
    final raw = await storage.read(key: _slot);
    final entries = raw == null
        ? <String>[]
        : (jsonDecode(raw) as List).cast<String>();
    saved
      ..clear()
      ..addAll(entries.where((e) => e.isNotEmpty));
    available = true;
  }

  Future<void> persist(String key, bool remember) async {
    if (!available) throw StateError('Storage unavailable');
    final next = {...saved};
    if (remember) {
      next.add(key);
    } else {
      next.remove(key);
    }
    if (next.isEmpty) {
      await storage.delete(key: _slot);
    } else {
      await storage.write(key: _slot, value: jsonEncode(next.toList()));
    }
    saved
      ..clear()
      ..addAll(next);
  }
}
