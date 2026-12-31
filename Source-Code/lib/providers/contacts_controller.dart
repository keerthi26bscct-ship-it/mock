import 'package:material_ui/material_ui.dart';

import '../core/constants/app_constants.dart';
import '../core/constants/storm_safety_data.dart';
import '../models/emergency_contact.dart';
import '../services/local_storage_service.dart';

class ContactsController extends ChangeNotifier {
  ContactsController({LocalStorageService? storage}) : _storage = storage {
    _load();
  }

  final LocalStorageService? _storage;
  List<EmergencyContact> _personalContacts = [];

  List<EmergencyContact> get presetHelplines => StormSafetyData.defaultContacts;
  List<EmergencyContact> get personalContacts => List.unmodifiable(_personalContacts);

  void _load() {
    final saved = _storage?.readJsonList(AppConstants.keyContacts);
    if (saved == null || saved.isEmpty) {
      _personalContacts = [];
      return;
    }
    _personalContacts = saved.map(EmergencyContact.fromJson).toList();
  }

  Future<void> addContact({
    required String name,
    required String phone,
    required String relation,
  }) async {
    final contact = EmergencyContact(
      id: 'contact-${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      phone: phone.trim(),
      relation: relation.trim().isEmpty ? 'Emergency Contact' : relation.trim(),
    );
    _personalContacts = [contact, ..._personalContacts];
    notifyListeners();
    await _persist();
  }

  Future<void> updateContact(EmergencyContact updated) async {
    _personalContacts = _personalContacts
        .map((contact) => contact.id == updated.id ? updated : contact)
        .toList();
    notifyListeners();
    await _persist();
  }

  Future<void> deleteContact(String id) async {
    _personalContacts = _personalContacts.where((contact) => contact.id != id).toList();
    notifyListeners();
    await _persist();
  }

  Future<void> clearPersonalContacts() async {
    _personalContacts = [];
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    await _storage?.writeJsonList(
      AppConstants.keyContacts,
      _personalContacts.map((contact) => contact.toJson()).toList(),
    );
  }
}
