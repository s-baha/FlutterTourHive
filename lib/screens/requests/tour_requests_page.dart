import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:first_project/models/tour_request.dart';

class TourRequestsPage extends StatefulWidget {
  final List<TourRequest> initialRequests; // передаем список заявок

  const TourRequestsPage({
    super.key,
    required this.initialRequests,
  });

  @override
  State<TourRequestsPage> createState() => _TourRequestsPageState();
}

class _TourRequestsPageState extends State<TourRequestsPage> {
  late List<TourRequest> _requests;
  int? _loadingIndex;

  @override
  void initState() {
    super.initState();
    _requests = List.from(widget.initialRequests);
  }

  Future<void> _handleAction(int index, bool accepted) async {
    setState(() => _loadingIndex = index);
    final req = _requests[index];

    try {
      final tourRef = FirebaseDatabase.instance.ref('tours/${req.tourId}');
      final tourSnap = await tourRef.get();
      if (!tourSnap.exists) throw Exception('Тур не найден');

      final tourData = tourSnap.value as Map;
      final groupLimit = (() {
        final g = tourData['group'];
        if (g is int) return g;
        if (g is String) return int.tryParse(g) ?? 0;
        return 0;
      })();

      if (groupLimit <= 0) throw Exception('Некорректный лимит мест');

      final plannedSnap = await FirebaseDatabase.instance.ref('plannedTours').get();
      int currentRequests = 0;
      if (plannedSnap.exists) {
        for (final child in plannedSnap.children) {
          final tours = child.value as Map;
          if (tours.containsKey(req.tourId)) {
            currentRequests++;
          }
        }
      }

      if (accepted) {
        if (currentRequests >= groupLimit) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Все места заняты')),
          );
          setState(() => _loadingIndex = null);
          return;
        }

        await FirebaseDatabase.instance
            .ref('plannedTours/${req.id}/${req.tourId}')
            .set({
          'status': 'accepted',
          'timestamp': DateTime.now().toIso8601String(),
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${req.name} добавлен(а) в тур')),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Заявка ${req.name} отклонена')),
        );
      }

      await FirebaseDatabase.instance
          .ref('requests/${req.tourId}/${req.id}')
          .update({'status': accepted ? 'accepted' : 'declined'});

      setState(() {
        _requests.removeAt(index);
        _loadingIndex = null;
      });
    } catch (e) {
      setState(() => _loadingIndex = null);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
            'Заявки на участие',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),centerTitle: true,
      ),
      body: _requests.isEmpty
          ? const Center(
        child: Text(
          'Нет ожидающих заявок',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      )
          : CustomScrollView(
        slivers: [
          SliverList(
            delegate: SliverChildBuilderDelegate(
                  (context, index) {
                final request = _requests[index];
                final isLoading = _loadingIndex == index;

                return Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 8),
                  child: AnimatedOpacity(
                    opacity: isLoading ? 0.6 : 1.0,
                    duration: const Duration(milliseconds: 300),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[200],
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundImage:
                                NetworkImage(request.avatarUrl),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      request.name,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      request.message,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      request.time,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.grey,
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius.circular(24),
                                    ),
                                  ),
                                  onPressed: isLoading
                                      ? null
                                      : () => _handleAction(index, false),
                                  child: isLoading
                                      ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child:
                                    CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                      : const Icon(Icons.close,
                                      color: Colors.white),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                    shape: RoundedRectangleBorder(
                                      borderRadius:
                                      BorderRadius.circular(24),
                                    ),
                                  ),
                                  onPressed: isLoading
                                      ? null
                                      : () => _handleAction(index, true),
                                  child: isLoading
                                      ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child:
                                    CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                      : const Icon(Icons.check,
                                      color: Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
              childCount: _requests.length,
            ),
          ),
        ],
      ),
    );
  }

}
