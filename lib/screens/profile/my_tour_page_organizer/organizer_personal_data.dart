import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class PersonalDataPage extends StatefulWidget {
  const PersonalDataPage({super.key});

  @override
  State<PersonalDataPage> createState() => _PersonalDataPageState();
}

class _PersonalDataPageState extends State<PersonalDataPage> {
  final User? user = FirebaseAuth.instance.currentUser;
  final DatabaseReference dbRef = FirebaseDatabase.instance.ref('users');

  final _nameController = TextEditingController();
  final _surnameController = TextEditingController();
  final _aboutController = TextEditingController();
  final _contactsController = TextEditingController();

  String? _day, _month, _year, _country, _gender;
  bool _loading = true;

  // ✅ Списки допустимых значений
  final List<String> countries = ['Kazakhstan', 'Russia', 'USA', 'Germany'];
  final List<String> genders = ['Male', 'Female'];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _surnameController.dispose();
    _aboutController.dispose();
    _contactsController.dispose();
    super.dispose();
  }

  Future<void> _loadUserData() async {
    if (user == null) return;
    final snapshot = await dbRef.child(user!.uid).get();
    if (snapshot.exists) {
      final data = Map<String, dynamic>.from(snapshot.value as Map);
      setState(() {
        _nameController.text = data['name'] ?? '';
        _surnameController.text = data['surname'] ?? '';
        _aboutController.text = data['about'] ?? '';
        _contactsController.text = data['contacts'] ?? '';

        // ✅ Проверяем, есть ли значения в списках
        _day = (data['day'] != null && data['day'].toString().isNotEmpty)
            ? data['day'].toString()
            : null;
        _month = (data['month'] != null && data['month'].toString().isNotEmpty)
            ? data['month'].toString()
            : null;
        _year = (data['year'] != null && data['year'].toString().isNotEmpty)
            ? data['year'].toString()
            : null;

        _country = (data['country'] != null &&
            countries.contains(data['country']))
            ? data['country']
            : null;

        _gender = (data['gender'] != null && genders.contains(data['gender']))
            ? data['gender']
            : null;

        _loading = false;
      });
    } else {
      setState(() => _loading = false);
    }
  }

  Future<void> _saveUserData() async {
    if (user == null) return;
    await dbRef.child(user!.uid).update({
      'name': _nameController.text.trim(),
      'surname': _surnameController.text.trim(),
      'about': _aboutController.text.trim(),
      'contacts': _contactsController.text.trim(),
      'day': _day ?? '',
      'month': _month ?? '',
      'year': _year ?? '',
      'country': _country ?? '',
      'gender': _gender ?? '',
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Данные сохранены ✅')),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Personal Data'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Name"),
            TextField(controller: _nameController),
            const SizedBox(height: 12),

            const Text("Surname"),
            TextField(controller: _surnameController),
            const SizedBox(height: 12),

            // Дата рождения
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _day,
                    hint: const Text('Day'),
                    items: List.generate(
                      31,
                          (i) => DropdownMenuItem(
                        value: '${i + 1}',
                        child: Text('${i + 1}'),
                      ),
                    ),
                    onChanged: (val) => setState(() => _day = val),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _month,
                    hint: const Text('Month'),
                    items: List.generate(
                      12,
                          (i) => DropdownMenuItem(
                        value: '${i + 1}',
                        child: Text('${i + 1}'),
                      ),
                    ),
                    onChanged: (val) => setState(() => _month = val),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    value: _year,
                    hint: const Text('Year'),
                    items: List.generate(
                      60,
                          (i) => DropdownMenuItem(
                        value: '${1965 + i}',
                        child: Text('${1965 + i}'),
                      ),
                    ),
                    onChanged: (val) => setState(() => _year = val),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Страна
            DropdownButtonFormField<String>(
              value: _country,
              hint: const Text('Country'),
              items: countries
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) => setState(() => _country = val),
            ),
            const SizedBox(height: 12),

            // Пол
            DropdownButtonFormField<String>(
              value: _gender,
              hint: const Text('Gender'),
              items: genders
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (val) => setState(() => _gender = val),
            ),
            const SizedBox(height: 12),

            const Text("About"),
            TextField(
              controller: _aboutController,
              maxLines: 3,
            ),
            const SizedBox(height: 12),

            const Text("Contacts"),
            TextField(controller: _contactsController),
            const SizedBox(height: 20),

            Center(
              child: ElevatedButton(
                onPressed: _saveUserData,
                style: ElevatedButton.styleFrom(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text(
                  "Save",
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
