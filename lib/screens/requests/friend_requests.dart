import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class FriendRequestsPage extends StatefulWidget {
  const FriendRequestsPage({super.key});

  @override
  State<FriendRequestsPage> createState() => _FriendRequestsPageState();
}

class _FriendRequestsPageState extends State<FriendRequestsPage> {
  bool _loading = true;
  List<Map<String, dynamic>> _pendingRequests = [];
  late DatabaseReference _requestsRef;

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _requestsRef = FirebaseDatabase.instance.ref('friendRequests/${user.uid}');
    final snapshot = await _requestsRef.get();

    if (snapshot.exists && snapshot.value is Map) {
      final allRequests = snapshot.value as Map<dynamic, dynamic>;
      final filtered = allRequests.entries
          .where((e) => e.value['status'] == 'pending')
          .map((e) => {
        'id': e.key,
        'userName': e.value['userName'] ?? 'Без имени',
        'status': e.value['status'],
      })
          .toList();
      setState(() {
        _pendingRequests = filtered;
        _loading = false;
      });
    } else {
      setState(() {
        _pendingRequests = [];
        _loading = false;
      });
    }
  }

  Future<void> _updateStatus(String id, String status) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final db = FirebaseDatabase.instance.ref();

    try {
      if (status == 'accepted') {
        final existing = await db.child('friends/${user.uid}/$id').get();
        if (!existing.exists) {
          await db.child('friends/${user.uid}/$id').set(true);
          await db.child('friends/$id/${user.uid}').set(true);
          await db.child('users/${user.uid}/friends/$id').set(true);
          await db.child('users/$id/friends/${user.uid}').set(true);
        }
        await db.child('friendRequests/${user.uid}/$id').remove();
        setState(() => _pendingRequests.removeWhere((req) => req['id'] == id));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Пользователь добавлен в друзья')),
        );
      } else {
        await db.child('friendRequests/${user.uid}/$id').remove();
        setState(() => _pendingRequests.removeWhere((req) => req['id'] == id));
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Запрос отклонён')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка при обработке: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Заявки на дружбу",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _pendingRequests.isEmpty
          ? const Center(
        child: Text(
          "Нет ожидающих заявок",
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      )
          : ListView.separated(
        padding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        itemCount: _pendingRequests.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final req = _pendingRequests[index];
          return Card(
            elevation: 3,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: Colors.blue.shade100,
                    child: const Icon(Icons.person,
                        size: 28, color: Colors.blue),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          req['userName'],
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          "Хочет добавить вас в друзья",
                          style: TextStyle(color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: () =>
                        _updateStatus(req['id'], 'accepted'),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.green.shade50,
                      padding:
                      const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    icon: const Icon(Icons.check, color: Colors.green),
                    label: const Text("Принять",
                        style: TextStyle(color: Colors.green)),
                  ),
                  const SizedBox(width: 8),
                  TextButton.icon(
                    onPressed: () =>
                        _updateStatus(req['id'], 'declined'),
                    style: TextButton.styleFrom(
                      backgroundColor: Colors.red.shade50,
                      padding:
                      const EdgeInsets.symmetric(horizontal: 8),
                    ),
                    icon: const Icon(Icons.close, color: Colors.red),
                    label: const Text("Отклонить",
                        style: TextStyle(color: Colors.red)),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
