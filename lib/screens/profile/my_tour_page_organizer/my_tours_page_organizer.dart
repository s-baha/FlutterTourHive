import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class MyToursPageOrganizer extends StatefulWidget {
  const MyToursPageOrganizer({super.key});

  @override
  State<MyToursPageOrganizer> createState() => _MyToursPageOrganizerState();
}

class _MyToursPageOrganizerState extends State<MyToursPageOrganizer> {
  final DatabaseReference _toursRef = FirebaseDatabase.instance.ref('tours');
  final User? _user = FirebaseAuth.instance.currentUser;

  List<Map<dynamic, dynamic>> _tours = [];
  bool _isLoading = true;
  String _selectedFilter = 'Все';

  @override
  void initState() {
    super.initState();
    _fetchTours();
  }

  Future<void> _fetchTours() async {
    if (_user == null) return;
    try {
      final snapshot = await _toursRef.get();
      if (snapshot.exists) {
        final data = snapshot.value as Map<dynamic, dynamic>;
        final List<Map<dynamic, dynamic>> loadedTours = [];
        data.forEach((key, value) {
          final tour = Map<dynamic, dynamic>.from(value);
          if (tour['guideId'] == _user!.uid) {
            tour['id'] = key;
            loadedTours.add(tour);
          }
        });
        setState(() {
          _tours = loadedTours;
          _isLoading = false;
        });
      } else {
        setState(() {
          _tours = [];
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Ошибка при загрузке туров: $e');
      setState(() => _isLoading = false);
    }
  }

  /// Определение статуса тура
  String getTourStatus(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'unknown';
    final parts = dateStr.split('—');
    if (parts.length != 2) return 'unknown';

    final start = DateTime.tryParse(parts[0].trim());
    final end = DateTime.tryParse(parts[1].trim());
    if (start == null || end == null) return 'unknown';

    final now = DateTime.now();
    if (end.isBefore(now)) return 'completed'; // Завершён
    if (start.isAfter(now)) return 'upcoming'; // Будущий
    if (start.isBefore(now) && end.isAfter(now)) return 'current'; // Текущий

    return 'unknown';
  }

  Color getStatusColor(String status) {
    switch (status) {
      case 'completed':
        return Colors.grey;
      case 'current':
        return Colors.blue;
      case 'upcoming':
        return Colors.green;
      default:
        return Colors.black26;
    }
  }

  Future<void> _deleteTour(String id) async {
    await _toursRef.child(id).remove();
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Тур удалён')));
    _fetchTours();
  }

  Future<void> _editTour(Map<dynamic, dynamic> tour) async {
    final descController = TextEditingController(text: tour['description']);
    final budgetController = TextEditingController(text: tour['budget']);
    final groupController =
    TextEditingController(text: tour['group']?.toString() ?? '');
    final countriesController = TextEditingController(
        text: (tour['countries'] as List?)?.join(', ') ?? '');
    final citiesController =
    TextEditingController(text: (tour['cities'] as List?)?.join(', ') ?? '');
    final includesController = TextEditingController(
        text: (tour['includes'] as List?)?.join(', ') ?? '');

    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Редактировать тур'),
          content: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(labelText: 'Описание'),
                ),
                TextField(
                  controller: budgetController,
                  decoration: const InputDecoration(labelText: 'Бюджет'),
                ),
                TextField(
                  controller: groupController,
                  keyboardType: TextInputType.number,
                  decoration:
                  const InputDecoration(labelText: 'Группа (кол-во)'),
                ),
                TextField(
                  controller: countriesController,
                  decoration: const InputDecoration(
                      labelText: 'Страны (через запятую)'),
                ),
                TextField(
                  controller: citiesController,
                  decoration:
                  const InputDecoration(labelText: 'Города (через запятую)'),
                ),
                TextField(
                  controller: includesController,
                  decoration: const InputDecoration(
                      labelText: 'Что включено (через запятую)'),
                ),
                const SizedBox(height: 8),
                Text(
                  "Дата тура редактируется при создании. "
                      "Чтобы изменить, создайте новый тур.",
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Отмена')),
            ElevatedButton(
              onPressed: () async {
                await _toursRef.child(tour['id']).update({
                  'description': descController.text.trim(),
                  'budget': budgetController.text.trim(),
                  'group': int.tryParse(groupController.text) ?? tour['group'],
                  'countries': countriesController.text
                      .split(',')
                      .map((e) => e.trim())
                      .toList(),
                  'cities': citiesController.text
                      .split(',')
                      .map((e) => e.trim())
                      .toList(),
                  'includes': includesController.text
                      .split(',')
                      .map((e) => e.trim())
                      .toList(),
                });
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Тур обновлён ✅')));
                _fetchTours();
              },
              child: const Text('Сохранить'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildTourCard(Map<dynamic, dynamic> tour) {
    final status = getTourStatus(tour['date']);
    final statusColor = getStatusColor(status);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: statusColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    (tour['countries'] as List?)?.join(', ') ??
                        'Страна не указана',
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                ),
              ],
            ),
            if (tour['cities'] != null)
              Text("Города: ${(tour['cities'] as List?)?.join(', ') ?? ''}"),
            if (tour['date'] != null && tour['date'] != "")
              Text("Даты: ${tour['date']}"),
            if (tour['budget'] != null) Text("Бюджет: ${tour['budget']}"),
            if (tour['group'] != null) Text("Группа: ${tour['group']} чел."),
            if (tour['includes'] != null)
              Text("Включено: ${(tour['includes'] as List?)?.join(', ')}"),
            if (tour['description'] != null)
              Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(
                  tour['description'],
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            const Divider(),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: const Icon(Icons.people, color: Colors.teal),
                  onPressed: () => _showParticipantsDialog(context, tour['id']),
                ),
                if (status == 'upcoming')
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () => _editTour(tour),
                  ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteTour(tour['id']),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filters = ['Все', 'Будущие', 'Текущие', 'Завершённые'];
    final filteredTours = _tours.where((tour) {
      if (_selectedFilter == 'Все') return true;
      final status = getTourStatus(tour['date']);
      switch (_selectedFilter) {
        case 'Будущие':
          return status == 'upcoming';
        case 'Текущие':
          return status == 'current';
        case 'Завершённые':
          return status == 'completed';
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Мои туры",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _tours.isEmpty
          ? const Center(child: Text("Нет туров"))
          : Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: filters.map((filter) {
                  return Padding(
                    padding:
                    const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(filter),
                      materialTapTargetSize:
                      MaterialTapTargetSize.shrinkWrap,
                      selected: _selectedFilter == filter,
                      onSelected: (_) {
                        setState(() => _selectedFilter = filter);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          // Список туров
          Expanded(
            child: RefreshIndicator(
              onRefresh: _fetchTours,
              child: ListView.builder(
                itemCount: filteredTours.length,
                itemBuilder: (context, index) {
                  return _buildTourCard(filteredTours[index]);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 🔹 Получаем участников
Future<List<Map<String, dynamic>>> _fetchParticipants(String tourId) async {
  final ref = FirebaseDatabase.instance.ref("plannedTours");
  final snap = await ref.get();
  final List<Map<String, dynamic>> participants = [];

  if (snap.exists) {
    for (final userNode in snap.children) {
      final userTours = userNode.value as Map?;
      if (userTours != null && userTours.containsKey(tourId)) {
        final userId = userNode.key!;
        final userSnap =
        await FirebaseDatabase.instance.ref("users/$userId").get();

        if (userSnap.exists) {
          final userData = Map<String, dynamic>.from(userSnap.value as Map);
          participants.add({
            'name': userData['name'] ?? '',
            'surname': userData['surname'] ?? '',
            'avatar': userData['avatarUrl'] ??
                "https://i.pravatar.cc/150?img=3", // дефолт
          });
        }
      }
    }
  }

  return participants;
}

/// 🔹 Диалог с участниками
Future<void> _showParticipantsDialog(BuildContext context, String tourId) async {
  final participants = await _fetchParticipants(tourId);

  if (participants.isEmpty) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Участники"),
        content: const Text("Пока никто не подписался на тур."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("OK"),
          ),
        ],
      ),
    );
    return;
  }

  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text("Участники"),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView.builder(
          shrinkWrap: true,
          itemCount: participants.length,
          itemBuilder: (context, index) {
            final user = participants[index];
            return ListTile(
              leading: CircleAvatar(
                backgroundImage: NetworkImage(user['avatar']),
              ),
              title: Text("${user['name']} ${user['surname']}"),
            );
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text("Закрыть"),
        ),
      ],
    ),
  );
}
