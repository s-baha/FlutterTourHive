import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class EditProfileScreen extends StatefulWidget {
  final bool isOrganizer; // 🔹 true = организатор, false = обычный пользователь

  const EditProfileScreen({super.key, required this.isOrganizer});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _surnameController = TextEditingController();
  final _aboutController = TextEditingController();
  final _countryController = TextEditingController();
  final _contactsController = TextEditingController();
  DateTime? _birthDate;
  String? _gender;
  final List<String> _allLanguages = ['English', 'Русский', 'Deutsch', 'Français'];
  List<String> _selectedLanguages = [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final ref = FirebaseDatabase.instance.ref('users/${user.uid}');
    final snapshot = await ref.get();
    if (snapshot.exists) {
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      setState(() {
        _nameController.text = data['name'] ?? '';
        _surnameController.text = data['surname'] ?? '';
        _aboutController.text = data['about'] ?? '';
        _countryController.text = data['country'] ?? '';
        _contactsController.text = data['contacts'] ?? '';
        if (data['birthDate'] != null) {
          _birthDate = DateTime.tryParse(data['birthDate']);
        }
        _gender = data['gender'];
        if (data['languages'] != null) {
          _selectedLanguages = List<String>.from(data['languages']);
        }
      });
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => _loading = true);

    final ref = FirebaseDatabase.instance.ref('users/${user.uid}');
    await ref.update({
      'name': _nameController.text.trim(),
      'surname': _surnameController.text.trim(),
      'about': _aboutController.text.trim(),
      'country': _countryController.text.trim(),
      'contacts': _contactsController.text.trim(),
      'birthDate': _birthDate?.toIso8601String(),
      'gender': _gender,
      // 🔹 Сохраняем языки только для организатора
      if (widget.isOrganizer) 'languages': _selectedLanguages,
      'updatedAt': DateTime.now().toIso8601String(),
    });

    setState(() => _loading = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Данные успешно сохранены ✅')),
      );
      Navigator.pop(context);
    }
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 20),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isOrganizer ? 'Профиль гида' : 'Личные данные'),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Имя'),
                validator: (v) => v == null || v.isEmpty ? 'Введите имя' : null,
              ),
              TextFormField(
                controller: _surnameController,
                decoration: const InputDecoration(labelText: 'Фамилия'),
              ),
              const SizedBox(height: 12),
              ListTile(
                title: Text(_birthDate == null
                    ? 'Выбрать дату рождения'
                    : 'Дата рождения: ${_birthDate!.day}.${_birthDate!.month}.${_birthDate!.year}'),
                trailing: const Icon(Icons.calendar_today),
                onTap: _pickBirthDate,
              ),
              TextFormField(
                controller: _countryController,
                decoration: const InputDecoration(labelText: 'Страна'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _gender,
                decoration: const InputDecoration(labelText: 'Пол'),
                items: const [
                  DropdownMenuItem(value: 'male', child: Text('Мужской')),
                  DropdownMenuItem(value: 'female', child: Text('Женский')),
                  DropdownMenuItem(value: 'other', child: Text('Другой')),
                ],
                onChanged: (val) => setState(() => _gender = val),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _contactsController,
                decoration: const InputDecoration(labelText: 'Контакты'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _aboutController,
                decoration: const InputDecoration(labelText: 'О себе'),
                maxLines: 3,
              ),
              const SizedBox(height: 12),

              // 🔹 Блок выбора языков только для организатора
              if (widget.isOrganizer) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: Wrap(
                    spacing: 8,
                    children: _allLanguages.map((lang) {
                      final selected = _selectedLanguages.contains(lang);
                      return FilterChip(
                        label: Text(lang),
                        selected: selected,
                        onSelected: (val) {
                          setState(() {
                            if (val) {
                              _selectedLanguages.add(lang);
                            } else {
                              _selectedLanguages.remove(lang);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 24),
              ],

              ElevatedButton.icon(
                onPressed: _saveProfile,
                icon: const Icon(Icons.save),
                label: const Text('Сохранить'),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
