import 'package:first_project/screens/others/MyToursPage.dart';
import 'package:first_project/screens/requests/friend_requests.dart';
import 'package:first_project/widgets/profile_menu_item_with_badge.dart';
import 'package:first_project/widgets/tour/add_tour_card.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../widgets/profile_menu_item.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/tour/tour_card.dart';
import '../../widgets/role_switch.dart';
import '../../widgets/openAddTourBottomSheet.dart';
import 'package:first_project/models/tour_request.dart';
import 'package:first_project/screens/profile/edit_profile_screen.dart';
import 'package:first_project/screens/profile/my_tour_page_organizer/my_tours_page_organizer.dart' hide MyToursPage;

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int selectedIndex = 0;
  bool _loadingRole = true;
  bool _savingRole = false;

  final List<TourCard> tours = [];
  bool _loadingRequests = false;
  List<TourRequest> requests = [];

  @override
  void initState() {
    super.initState();
    _loadUserRole();
  }

  Stream<Map<String, int>> _friendsAndToursStream() async* {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      yield {'friends': 0, 'tours': 0};
      return;
    }

    final friendsRef = FirebaseDatabase.instance.ref('friends/${user.uid}');
    final plannedRef = FirebaseDatabase.instance.ref('plannedTours/${user.uid}');
    final toursRef = FirebaseDatabase.instance.ref('tours');

    while (true) {
      // === Друзья ===
      final friendsSnap = await friendsRef.get();
      final friendsCount = friendsSnap.exists ? friendsSnap.children.length : 0;

      int toursCount = 0;

      if (selectedIndex == 0) {
        // 👤 Пользователь → все его запланированные туры
        final plannedSnap = await plannedRef.get();
        toursCount = plannedSnap.exists ? plannedSnap.children.length : 0;
      } else {
        // 🧭 Организатор → считаем завершённые туры
        final toursSnap = await toursRef.get();
        if (toursSnap.exists && toursSnap.value is Map) {
          final toursMap = toursSnap.value as Map<dynamic, dynamic>;
          toursCount = toursMap.values.where((tour) {
            if (tour is! Map) return false;
            if (tour['guideId'] != user.uid) return false;

            final dateStr = tour['date'] as String? ?? '';
            final parts = dateStr.split('—');
            if (parts.length != 2) return false;

            final start = DateTime.tryParse(parts[0].trim());
            final end = DateTime.tryParse(parts[1].trim());
            if (start == null || end == null) return false;

            return end.isBefore(DateTime.now()); // Завершён
          }).length;
        }
      }

      yield {
        'friends': friendsCount,
        'tours': toursCount,
      };

      await Future.delayed(const Duration(seconds: 2));
    }
  }



  Future<String> _getUserName() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return "Гость";

    final ref = FirebaseDatabase.instance.ref('users/${user.uid}');
    final snapshot = await ref.get();
    if (!snapshot.exists) return "Без имени";

    final name = snapshot.child('name').value as String? ?? "";
    final surname = snapshot.child('surname').value as String? ?? "";
    return "$name $surname".trim().isEmpty ? "Без имени" : "$name $surname".trim();
  }

  Future<void> _loadUserRole() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final ref = FirebaseDatabase.instance.ref('users/${user.uid}/roleIndex');
    final snap = await ref.get();
    setState(() {
      selectedIndex = snap.exists ? snap.value as int : 0;
      _loadingRole = false;
    });
  }

  Future<void> _saveUserRole(int index) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    await FirebaseDatabase.instance.ref('users/${user.uid}/roleIndex').set(index);
  }

  Future<void> _onRoleChanged(int newIndex) async {
    if (newIndex == selectedIndex) return;
    setState(() => _savingRole = true);
    await _saveUserRole(newIndex);
    await Future.delayed(const Duration(milliseconds: 300));
    setState(() {
      selectedIndex = newIndex;
      _savingRole = false;
    });
  }

  Future<void> sendTourRequest(String tourId, String message) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final userRef = FirebaseDatabase.instance.ref('users/${user.uid}');
    final userName = _getUserName();

    final ref = FirebaseDatabase.instance.ref('requests/$tourId/${user.uid}');

    // Проверяем, есть ли уже заявка от этого пользователя на этот тур
    final snapshot = await ref.get();
    if (snapshot.exists) {
      return; // Заявка уже есть
    }


    await ref.set({
      'userId': user.uid,
      'userName': userName,
      'message': message,
      'status': 'pending',
      'timestamp': DateTime.now().toIso8601String(),
    });
  }
  Future<Map<String, int>> _fetchFriendsAndToursCount() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return {"friends": 0, "tours": 0};

    final userRef = FirebaseDatabase.instance.ref('users/${user.uid}');
    final toursRef = FirebaseDatabase.instance.ref('tours');

    // Получаем друзей
    final userSnap = await userRef.get();
    int friendsCount = 0;
    if (userSnap.exists && userSnap.child('friends').exists) {
      final friends = userSnap.child('friends').value as Map<dynamic, dynamic>;
      friendsCount = friends.length;
    }

    // Получаем количество туров, где он организатор
    final toursSnap = await toursRef.get();
    int toursCount = 0;
    if (toursSnap.exists && toursSnap.value is Map) {
      final toursMap = toursSnap.value as Map<dynamic, dynamic>;
      toursCount = toursMap.values
          .where((tour) => tour['organizerId'] == user.uid)
          .length;
    }

    return {"friends": friendsCount, "tours": toursCount};
  }

  void _openAddTourForm(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text("Добавить тур")),
          body: const SingleChildScrollView(
            child: AddTourCard(), // теперь можно без аргументов
          ),
        ),
      ),
    );
  }




//   void _openAddTourForm(BuildContext context) {
//     openAddTourBottomSheet(context, (newTour) {
//       setState(() => tours.add(newTour));
//     });
//   }

  /// Загружаем заявки только для текущего организатора
  Future<void> _fetchRequests() async {
    setState(() {
      _loadingRequests = true;
      requests = [];
    });

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => _loadingRequests = false);
      return;
    }

    try {
      final toursRef = FirebaseDatabase.instance.ref('tours');
      final toursSnapshot = await toursRef.get();

      if (!toursSnapshot.exists) {
        setState(() => _loadingRequests = false);
        return;
      }

      final List<TourRequest> loaded = [];
      final Map<dynamic, dynamic> toursMap = toursSnapshot.value as Map<dynamic, dynamic>;

      for (var entry in toursMap.entries) {
        final tourId = entry.key;
        final tourData = entry.value;

        // Только туры текущего организатора
        if (tourData['organizerId'] != user.uid) continue;

        final requestsRef = FirebaseDatabase.instance.ref('requests/$tourId');
        final requestsSnap = await requestsRef.get();

        if (requestsSnap.exists && requestsSnap.value is Map) {
          final requestsMap = requestsSnap.value as Map<dynamic, dynamic>;

          requestsMap.forEach((userId, reqData) {
            final status = reqData['status'] ?? 'pending';

            // ❗ Показываем только новые или ожидающие заявки
            if (status == 'pending') {
              loaded.add(TourRequest(
                id: userId,
                tourId: tourId,
                name: reqData['userName'] ?? 'Без имени',
                message: reqData['message'] ?? 'Хочет присоединиться к туру',
                avatarUrl: 'https://i.pravatar.cc/150?u=${reqData['userId']}',
                time: reqData['timestamp'] ?? '',
                organizerId: user.uid,
              ));
            }
          });
        }
      }

      setState(() {
        requests = loaded;
        _loadingRequests = false;
      });

      debugPrint('Loaded requests count: ${requests.length}');
    } catch (e) {
      debugPrint('Error fetching requests: $e');
      setState(() => _loadingRequests = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingRole) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return AppScaffold(
      currentIndex: 1,
      appBar: AppBar(
        title: const Text(
          "TourHive",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      child: Column(
        children: [
          // Аватар + фон
          Stack(
            clipBehavior: Clip.none,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
                child: Image.network(
                  "https://upload.wikimedia.org/wikipedia/commons/a/a8/Tour_Eiffel_Wikimedia_Commons.jpg",
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                bottom: -40,
                left: 16,
                child: CircleAvatar(
                  radius: 54,
                  backgroundColor: Colors.white,
                  child: const CircleAvatar(
                    radius: 52,
                    backgroundImage: NetworkImage("https://i.pravatar.cc/150?img=12"),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),

          // Имя
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Flexible(
                  child: FutureBuilder<String>(
                    future: _getUserName(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Text("Загрузка...", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold));
                      } else if (snapshot.hasError) {
                        return const Text("Ошибка", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold));
                      } else {
                        return Text(
                          snapshot.data ?? "Без имени",
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          maxLines: 2,
                        );
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          StreamBuilder<Map<String, int>>(
            stream: _friendsAndToursStream(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(16),
                  child: CircularProgressIndicator(),
                );
              }
              final data = snapshot.data!;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.group, size: 20),
                        const SizedBox(width: 4),
                        Text("${data['friends']} Friends",
                            style: const TextStyle(fontWeight: FontWeight.w500)),
                      ],
                    ),
                    const SizedBox(width: 20),
                    Row(
                      children: [
                        const Icon(Icons.public, size: 20),
                        const SizedBox(width: 4),
                        Text("${data['tours']} Tours",
                            style: const TextStyle(fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
          RoleSwitch(initialIndex: selectedIndex, onChanged: _onRoleChanged),
          if (_savingRole) const Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator()),
          const SizedBox(height: 20),

          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: selectedIndex == 0 ? _buildUserProfile() : _buildOrganizerProfile(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserProfile() {
    return ListView(
      key: const ValueKey('user'),
      padding: const EdgeInsets.all(16),
      children: [
        ProfileMenuItem(icon: Icons.person, text: "Личные данные", onTap: () {
          Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen(isOrganizer: false)));
        }),
        ProfileMenuItem(
          icon: Icons.calendar_month,
          text: "Запланированные туры",
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyToursPage())),
        ),
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text("Выйти", style: TextStyle(color: Colors.red)),
          onTap: () async {
            await FirebaseAuth.instance.signOut();
            Navigator.pushReplacementNamed(context, '/login');
          },
        ),
      ],
    );
  }

  Widget _buildOrganizerProfile() {
    return ListView(
      key: const ValueKey('organizer'),
      padding: const EdgeInsets.all(16),
      children: [
        ProfileMenuItem(
          icon: Icons.person,
          text: "Личные данные",
          onTap: () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => const EditProfileScreen(isOrganizer: true)));
          },
        ),
        ProfileMenuItem(icon: Icons.add, text: "Добавить тур", onTap: () => _openAddTourForm(context)),
        ProfileMenuItem(
          icon: Icons.tour,
          text: "Мои туры",
          onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MyToursPageOrganizer())),
        ),
        StreamBuilder<int>(
          stream: tourRequestsCountStream(),
          builder: (context, snapshot) {
            final count = snapshot.data ?? 0;
            return ProfileMenuItemWithBadge(
              icon: Icons.messenger_outline,
              text: "Заявки на туры",
              count: count,
              onTap: () async {
                await _fetchRequests();
                Navigator.pushNamed(
                  context,
                  '/tourRequests',
                  arguments: requests,
                );
              },
            );
          },
        ),

        StreamBuilder<int>(
          stream: friendRequestsCountStream(),
          builder: (context, snapshot) {
            final count = snapshot.data ?? 0;
            return ProfileMenuItemWithBadge(
              icon: Icons.group,
              text: "Заявки на дружбу",
              count: count,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FriendRequestsPage()),
                );
              },
            );
          },
        ),

        if (tours.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 16), child: Column(children: tours)),
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text("Выйти", style: TextStyle(color: Colors.red)),
          onTap: () async {
            await FirebaseAuth.instance.signOut();
            Navigator.pushReplacementNamed(context, '/login');
          },
        ),
      ],
    );
  }
}

Stream<int> friendRequestsCountStream() {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return const Stream.empty();

  return FirebaseDatabase.instance
      .ref('friendRequests/${user.uid}')
      .onValue
      .map((event) {
    final data = event.snapshot.value;
    if (data == null) return 0;

    if (data is Map) {
      final map = Map<String, dynamic>.from(data);
      // если много заявок
      return map.values
          .where((e) =>
      e is Map &&
          e.containsKey('status') &&
          e['status'] == 'pending')
          .length;
    } else if (data is Map<String, dynamic>) {
      // если только одна заявка (как у тебя сейчас)
      return (data['status'] == 'pending') ? 1 : 0;
    }

    return 0;
  });
}

Stream<int> tourRequestsCountStream() {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return const Stream.empty();

  return FirebaseDatabase.instance
      .ref('requests')
      .onValue
      .map((event) {
    final data = event.snapshot.value;
    if (data == null) return 0;

    final map = Map<String, dynamic>.from(data as Map);

    int count = 0;

    for (final tour in map.values) {
      if (tour is Map) {
        for (final req in tour.values) {
          if (req is Map &&
              req['organizerId'] == user.uid &&
              req['status'] == 'pending') {
            count++;
          }
        }
      }
    }

    return count;
  });
}


