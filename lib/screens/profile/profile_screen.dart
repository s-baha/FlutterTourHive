import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../widgets/profile_menu_item.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/tour_card.dart';
import '../../widgets/role_switch.dart';
import '../../widgets/openAddTourBottomSheet.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int selectedIndex = 0; // 0 = обычный, 1 = организатор
  bool _loadingRole = true;
  bool _savingRole = false;
  final List<TourCard> tours = [];

  @override
  void initState() {
    super.initState();
    _loadUserRole();
  }
  Future<String> _getUserName() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return "Гость";

    final ref = FirebaseDatabase.instance.ref('users/${user.uid}');
    final snapshot = await ref.get();

    if (snapshot.exists) {
      final name = snapshot.child('name').value as String? ?? "";
      final surname = snapshot.child('surname').value as String? ?? "";
      return "$name $surname".trim().isEmpty ? "Без имени" : "$name $surname".trim();
    } else {
      return "Без имени";
    }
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
    if (newIndex == selectedIndex) return; // ничего не делаем, если не изменилось
    setState(() => _savingRole = true);
    await _saveUserRole(newIndex);
    await Future.delayed(const Duration(milliseconds: 300));
    setState(() {
      selectedIndex = newIndex;
      _savingRole = false;
    });
  }

  void _openAddTourForm(BuildContext context) {
    openAddTourBottomSheet(context, (newTour) {
      setState(() => tours.add(newTour));
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loadingRole) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return AppScaffold(
      currentIndex: 1,
      appBar: AppBar(
        title: const Text("TourHive",
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      child: Column(
        children: [
        // 🌆 Фон + аватар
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

// 🧑 Имя и статистика
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Имя из Firebase
              Flexible(
                fit: FlexFit.tight,
                child: FutureBuilder<String>(
                  future: _getUserName(),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Text(
                        "Загрузка...",
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      );
                    } else if (snapshot.hasError) {
                      return const Text(
                        "Ошибка",
                        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                      );
                    } else {
                      final fullName = snapshot.data ?? "Без имени";
                      return Text(
                        fullName,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        softWrap: true,
                        overflow: TextOverflow.visible,
                      );
                    }
                  },
                ),
              ),

              const SizedBox(width: 8),

              // 📊 Статистика (друзья и туры)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: const [
                  Icon(Icons.people, size: 30, color: Colors.blue),
                  SizedBox(width: 4),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("458", style: TextStyle(fontWeight: FontWeight.bold)),
                      Text("Friends", style: TextStyle(fontSize: 12)),
                    ],
                  ),
                  SizedBox(width: 16),
                  Icon(Icons.map, size: 30, color: Colors.green),
                  SizedBox(width: 4),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("27", style: TextStyle(fontWeight: FontWeight.bold)),
                      Text("Tours", style: TextStyle(fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),

          const SizedBox(height: 20),
          RoleSwitch(initialIndex: selectedIndex, onChanged: _onRoleChanged),
          if (_savingRole)
            const Padding(
              padding: EdgeInsets.all(8),
              child: CircularProgressIndicator(),
            ),
          const SizedBox(height: 20),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: selectedIndex == 0
                  ? _buildUserProfile() // контент обычного пользователя
                  : _buildOrganizerProfile(), // контент организатора
            ),
          ),
        ],
      ),
    );
  }

  /// Виджет обычного пользователя
  Widget _buildUserProfile() {
    return ListView(
      key: const ValueKey('user'),
      padding: const EdgeInsets.all(16),
      children: [
        ProfileMenuItem(
            icon: Icons.person, text: "Личные данные", onTap: () {}),
        ProfileMenuItem(
            icon: Icons.calendar_month,
            text: "Запланированные туры",
            onTap: () {}),
        ProfileMenuItem(
            icon: Icons.history, text: "Завершённые туры", onTap: () {}),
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

  /// Виджет организатора
  Widget _buildOrganizerProfile() {
    return ListView(
      key: const ValueKey('organizer'),
      padding: const EdgeInsets.all(16),
      children: [
        ProfileMenuItem(
          icon: Icons.add,
          text: "Добавить тур",
          onTap: () => _openAddTourForm(context),
        ),
        ProfileMenuItem(
            icon: Icons.calendar_month,
            text: "Заявки на туры",
            onTap: () {}),
        ProfileMenuItem(
            icon: Icons.history,
            text: "Завершённые туры",
            onTap: () {}),
        ListTile(
          leading: const Icon(Icons.logout, color: Colors.red),
          title: const Text("Выйти", style: TextStyle(color: Colors.red)),
          onTap: () async {
            await FirebaseAuth.instance.signOut();
            Navigator.pushReplacementNamed(context, '/login');
          },
        ),
        if (tours.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Column(
              children: tours,
            ),
          ),
      ],
    );
  }
}
