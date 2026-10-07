import 'package:first_project/models/tour_request.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'dart:async';

Stream<List<Map<String, dynamic>>> notificationsStream() {
  final controller = StreamController<List<Map<String, dynamic>>>.broadcast();
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) {
    controller.add([]);
    return controller.stream;
  }

  final friendRef = FirebaseDatabase.instance.ref('friendRequests/${user.uid}');
  final toursRef = FirebaseDatabase.instance.ref('requests');

  void update() async {
    final List<Map<String, dynamic>> all = [];

    // Друзья
    final friendSnap = await friendRef.get();
    if (friendSnap.exists && friendSnap.value is Map) {
      final friends = Map<String, dynamic>.from(friendSnap.value as Map);
      friends.forEach((key, value) {
        final v = Map<String, dynamic>.from(value as Map);
        if (v['status'] == 'pending') {
          all.add({
            'type': 'friend',
            'title': '${v['userName'] ?? 'Без имени'} хочет добавить вас в друзья',
            'id': key,
          });
        }
      });
    }

    // Туры
    final toursSnap = await toursRef.get();
    if (toursSnap.exists && toursSnap.value is Map) {
      final toursMap = Map<String, dynamic>.from(toursSnap.value as Map);
      for (final tourEntry in toursMap.entries) {
        final tourId = tourEntry.key;
        final requestsMap = Map<String, dynamic>.from(tourEntry.value as Map);
        for (final reqEntry in requestsMap.entries) {
          final reqId = reqEntry.key;
          final req = Map<String, dynamic>.from(reqEntry.value as Map);
          if (req['organizerId'] == user.uid && req['status'] == 'pending') {
            all.add({
              'type': 'tour',
              'title': '${req['userName'] ?? 'Без имени'} отправил(а) заявку на тур',
              'tourId': tourId,
              'userId': reqId,
            });
          }
        }
      }
    }

    controller.add(all);
  }

  // Подписки на изменения
  final friendSub = friendRef.onValue.listen((_) => update());
  final tourSub = toursRef.onValue.listen((_) => update());

  // Первичная загрузка
  update();

  // Очистка при закрытии потока
  controller.onCancel = () {
    friendSub.cancel();
    tourSub.cancel();
  };

  return controller.stream;
}
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Уведомления')),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: notificationsStream(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final notifications = snapshot.data!;
          if (notifications.isEmpty) {
            return const Center(child: Text('Нет новых уведомлений'));
          }

          return ListView.builder(
            itemCount: notifications.length,
            itemBuilder: (context, index) {
              final notif = notifications[index];
              return ListTile(
                leading: Icon(
                  notif['type'] == 'tour' ? Icons.tour : Icons.person_add,
                  color: Colors.blue,
                ),
                title: Text(notif['title'] ?? ''),
                onTap: () async {
                  if (notif['type'] == 'tour') {
                    final tourId = notif['tourId'];

                    final ref = FirebaseDatabase.instance.ref('requests/$tourId');
                    final snapshot = await ref.get();
                    final List<TourRequest> pendingRequests = [];

                    if (snapshot.exists) {
                      final requestsMap = Map<String, dynamic>.from(snapshot.value as Map);
                      requestsMap.forEach((key, value) {
                        final reqMap = Map<String, dynamic>.from(value as Map);
                        if (reqMap['status'] == 'pending') {
                          // Используем фабрику
                          pendingRequests.add(TourRequest.fromMap(key, {
                            ...reqMap,
                            'tourId': tourId,
                          }));
                        }
                      });
                    }

                    if (pendingRequests.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Нет заявок')),
                      );
                      return;
                    }

                    Navigator.pushNamed(
                      context,
                      '/tourRequests',
                      arguments: pendingRequests,
                    );
                  } else if (notif['type'] == 'friend') {
                    Navigator.pushNamed(context, '/friendRequests');
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}
