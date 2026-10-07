import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class MyToursPage extends StatefulWidget {
  const MyToursPage({Key? key}) : super(key: key);

  @override
  State<MyToursPage> createState() => _MyToursPageState();
}

class _MyToursPageState extends State<MyToursPage> {
  final User? _user = FirebaseAuth.instance.currentUser;
  bool _isLoading = true;
  List<Map<String, dynamic>> _myTours = [];
  String _selectedFilter = 'Все';

  @override
  void initState() {
    super.initState();
    _fetchTours();
  }

  /// Получение туров пользователя
  Future<void> _fetchTours() async {
    if (_user == null) return;
    setState(() => _isLoading = true);

    try {
      // Загружаем plannedTours для пользователя
      final plannedSnapshot = await FirebaseDatabase.instance
          .ref('plannedTours/${_user!.uid}')
          .get();
      if (!plannedSnapshot.exists) {
        setState(() {
          _myTours = [];
          _isLoading = false;
        });
        return;
      }

      final plannedData =
      Map<String, dynamic>.from(plannedSnapshot.value as Map);
      final acceptedTourIds = plannedData.entries
          .where((e) => e.value['status'] == 'accepted')
          .map((e) => e.key)
          .toList();

      if (acceptedTourIds.isEmpty) {
        setState(() {
          _myTours = [];
          _isLoading = false;
        });
        return;
      }

      // Загружаем все туры
      final toursSnap =
      await FirebaseDatabase.instance.ref('tours').get();
      if (!toursSnap.exists) {
        setState(() {
          _myTours = [];
          _isLoading = false;
        });
        return;
      }

      final toursData = Map<String, dynamic>.from(toursSnap.value as Map);
      final tours = toursData.entries
          .where((e) => acceptedTourIds.contains(e.key))
          .map((e) {
        final tour = Map<String, dynamic>.from(e.value);
        tour['id'] = e.key;
        return tour;
      }).toList();

      setState(() {
        _myTours = tours;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Ошибка при загрузке туров: $e');
      setState(() => _isLoading = false);
    }
  }

  /// Определяем статус тура
  String getTourStatus(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return 'unknown';
    final parts = dateStr.split('—');
    if (parts.length != 2) return 'unknown';

    final start = DateTime.tryParse(parts[0].trim());
    final end = DateTime.tryParse(parts[1].trim());
    if (start == null || end == null) return 'unknown';

    final now = DateTime.now();
    if (end.isBefore(now)) return 'completed';
    if (start.isAfter(now)) return 'upcoming';
    if (start.isBefore(now) && end.isAfter(now)) return 'current';

    return 'unknown';
  }

  /// Цвет для кружочка статуса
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

  Widget _buildTourCard(Map<String, dynamic> tour) {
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
                    "Гид: ${tour['guideName'] ?? ''} ${tour['guideSurname'] ?? ''}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text("Дата: ${tour['date'] ?? 'Не указана'}"),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.attach_money, size: 18),
                const SizedBox(width: 6),
                Text("Бюджет: ${tour['budget'] ?? '-'}"),
                const Spacer(),
                const Icon(Icons.group, size: 18),
                const SizedBox(width: 6),
                Text("Группа: ${tour['group'] ?? '-'} чел."),
              ],
            ),
            const SizedBox(height: 6),
            if (tour['countries'] != null)
              Text(
                  "Страны: ${(tour['countries'] as List?)?.join(', ') ?? ''}"),
            if (tour['cities'] != null)
              Text("Города: ${(tour['cities'] as List?)?.join(', ') ?? ''}"),
            if (tour['description'] != null)
              Padding(
                padding: const EdgeInsets.only(top: 6.0),
                child: Text(
                  tour['description'],
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            if (tour['includes'] != null &&
                (tour['includes'] as List).isNotEmpty) ...[
              const SizedBox(height: 8),
              const Text("Что включено:",
                  style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              ...(tour['includes'] as List<dynamic>).map((item) => Row(
                children: [
                  const Icon(Icons.check,
                      color: Colors.green, size: 18),
                  const SizedBox(width: 6),
                  Text(item.toString()),
                ],
              )),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filters = ['Все', 'Будущие', 'Текущие', 'Завершённые'];
    final filteredTours = _myTours.where((tour) {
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
          'Мои туры',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _myTours.isEmpty
          ? const Center(child: Text("Нет туров"))
          : Column(
        children: [
          const SizedBox(height: 4),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: filters.map((filter) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(filter,
                        style: const TextStyle(fontSize: 13)),
                    selected: _selectedFilter == filter,
                    onSelected: (_) {
                      setState(() => _selectedFilter = filter);
                    },
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _fetchTours,
              child: ListView.builder(
                itemCount: filteredTours.length,
                itemBuilder: (context, index) =>
                    _buildTourCard(filteredTours[index]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
