import 'package:flutter/material.dart';
import '../info_box.dart';
import '../icons_box.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import '../../models/tour.dart';

class TourCard extends StatefulWidget {
  final String guideName;
  final String guideSurname;
  final List<String> countries;
  final List<String> cities;
  final String description;
  final double rating;
  final int reviews;
  final String date;
  final String budget;
  final int group;
  final int requests;
  final String places;
  final String organizerId;
  final String tourId;
  /// 🔹 новые параметры
  final List<RouteTimelineItemData> route;
  final List<String> includes;
  final List<IconData> icons;

  final String imageUrl;
  final String avatarUrl;

  const TourCard({
    super.key,
    required this.guideName,
    required this.guideSurname,
    required this.countries,
    required this.cities,
    required this.description,
    required this.rating,
    required this.reviews,
    required this.date,
    required this.budget,
    required this.group,
    required this.requests,
    required this.places,
    required this.route,
    required this.includes,
    required this.icons,
    required this.organizerId, // ✅ добавлено
    required this.tourId, // 🔹 добавь сюда

    this.imageUrl = "https://picsum.photos/400", // 🔹 дефолт
    this.avatarUrl = "https://i.pravatar.cc/150?img=12", // 🔹 дефолт
  });

  @override
  State<TourCard> createState() => _TourCardState();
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

// вместо использования tour.guideName / guideSurname напрямую
Future<Map<String, String>> _fetchGuideInfo(String organizerId) async {
  final snap = await FirebaseDatabase.instance.ref('users/$organizerId').get();
  if (!snap.exists) return {'name': 'Без имени', 'surname': ''};
  final data = Map<String, dynamic>.from(snap.value as Map);
  return {
    'name': data['name'] ?? '',
    'surname': data['surname'] ?? '',
  };
}


class _TourCardState extends State<TourCard>
    with SingleTickerProviderStateMixin {
  bool isExpanded = false;
  bool showFullIncludes = false;
  bool showFullRoute = false;
  Future<void> _joinTour() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Пожалуйста, войдите в систему')),
      );
      return;
    }

    final DatabaseReference requestsRef = FirebaseDatabase.instance
        .ref('requests/${widget.tourId}/${user.uid}');

    final snapshot = await requestsRef.get();


    final userName = await _getUserName();

    if (snapshot.exists) {
      // ✅ Уже есть заявка — не создаём повторно
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Вы уже отправили заявку на этот тур')),
      );
      return;
    }

    final request = {
      'userId': user.uid,
      'userName': userName ?? 'Аноним',
      'timestamp': DateTime.now().toIso8601String(),
      'status': 'pending',
      'online': true,
      'tourTitle': "${widget.countries.join(', ')} - ${widget.cities.join(', ')}",
      'organizerId': widget.organizerId,
      'tourId': widget.tourId,
    };

    try {
      await requestsRef.set(request);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Заявка успешно отправлена ✅')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка при отправке: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final duration = _calculateDuration(widget.date);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 4,
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Column(

            children: [

              // фото тура
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(20),
                  topRight: Radius.circular(20),
                ),
                child: Image.network(
                  widget.imageUrl,
                  height: 160,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),

              const SizedBox(height: 100),

              Text(
                "${widget.countries.join(", ")} - ${widget.cities.join(", ")}",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 0,
                ),
                child: Column(
                  children: [
                    Text(
                      widget.description,
                      style: const TextStyle(color: Colors.black54),
                      maxLines: 1,
                    ),
                    const SizedBox(height: 12),

                    buildInfoBox(
                      Icons.calendar_today,
                      widget.date.trim().isEmpty
                          ? "Date: Не указано автором"
                          : duration == null
                          ? "Date: ${widget.date}"
                          : "Date: ${widget.date}  •  $duration дн.",
                      borderColor: Colors.blue,
                    ),

                    Row(
                      children: [
                        Expanded(
                          child: buildInfoBox(
                            Icons.attach_money,
                            "Budget: ${widget.budget}", // 🔹 Всё в одну строку
                            borderColor: Colors.green,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: FutureBuilder<DataSnapshot>(
                            future: FirebaseDatabase.instance.ref('plannedTours').get(),
                            builder: (context, snapshot) {
                              // Без данных
                              if (!snapshot.hasData || !snapshot.data!.exists) {
                                return buildInfoBox(
                                  Icons.group,
                                  "Group: 0/${widget.group}",
                                  borderColor: Colors.purple,
                                );
                              }

                              // Подсчёт занятых мест
                              int used = 0;
                              for (final child in snapshot.data!.children) {
                                final tours = child.value as Map?;
                                if (tours != null && tours.containsKey(widget.tourId)) {
                                  used++;
                                }
                              }

                              // Приводим лимит к числу, даже если вдруг передан как строка
                              final groupLimit = int.tryParse(widget.group.toString()) ?? 0;

                              return buildInfoBox(
                                Icons.group,
                                "Group: $used/$groupLimit",
                                borderColor: Colors.purple,
                              );
                            },
                          ),
                        ),
                      ],
                    ),

                    buildInfoBox(
                      Icons.place,
                      widget.places.trim().isEmpty
                          ? "Places: Не указано автором"
                          : "Places: ${widget.places}",
                      borderColor: Colors.orange,
                    ),

                    // ✅ iconsBox теперь подается извне
                    buildIconsBox(
                        widget.icons,
                        borderColor: Colors.brown),

                    const SizedBox(height: 12),

                    // 🔽 Кнопка View More
                    InkWell(
                      onTap: () {
                        setState(() => isExpanded = !isExpanded);
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            isExpanded ? "" : "",
                            style: const TextStyle(
                              color: Colors.blue,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                          Icon(
                            isExpanded
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            color: Colors.blue,
                            size: 36,
                          ),
                        ],
                      ),
                    ),

                    // 🔽 Анимированное раскрытие
                    AnimatedSize(
                      duration: const Duration(milliseconds: 400),
                      curve: Curves.easeInOut,
                      child: isExpanded
                          ? Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // ===== ROUTE =====
                                  const Text(
                                    "Маршрут:",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),

                                  Container(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      gradient: const LinearGradient(
                                        colors: [
                                          Color(0xFF2196F3),
                                          Color(0xFF0D47A1),
                                        ],
                                        begin: Alignment.centerLeft,
                                        end: Alignment.centerRight,
                                      ),
                                    ),
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      children: [
                                        for (var item in widget.route)
                                          RouteTimelineItem(
                                            date: item.date,
                                            time: "",
                                            country: item.city,
                                            place: item.description,
                                          ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 16),

                                  // ===== INCLUDES =====
                                  const Text(
                                    "What's included:",
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 8),

                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      border: Border.all(
                                        color: Colors.blue,
                                        width: 1.5,
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        for (var inc in widget.includes.take(
                                          showFullIncludes
                                              ? widget.includes.length
                                              : 5,
                                        ))
                                          Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 4,
                                            ),
                                            child: Text("- $inc"),
                                          ),
                                        if (widget.includes.length > 5)
                                          Align(
                                            alignment: Alignment.centerRight,
                                            child: TextButton(
                                              style: TextButton.styleFrom(
                                                padding: EdgeInsets.zero,
                                                // убираем внутренние отступы
                                                minimumSize: const Size(0, 0),
                                                // минимальный размер
                                                tapTargetSize: MaterialTapTargetSize
                                                    .shrinkWrap, // убирает лишний hitbox
                                              ),
                                              onPressed: () {
                                                setState(
                                                  () => showFullIncludes =
                                                      !showFullIncludes,
                                                );
                                              },
                                              child: Text(
                                                showFullIncludes
                                                    ? "View Less"
                                                    : "View More",
                                                style: const TextStyle(
                                                  color: Colors.blue,
                                                  fontSize: 10, // размер шрифта
                                                ),
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(height: 20),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Builder(
                                          builder: (context) {
                                            final user = FirebaseAuth.instance.currentUser;
                                            final isOwner =
                                                user != null && user.uid == widget.organizerId;

                                            // 🟢 Если владелец тура — просто текст
                                            if (isOwner) {
                                              return Container(
                                                height: 36,
                                                alignment: Alignment.center,
                                                decoration: BoxDecoration(
                                                  color: Colors.grey.shade300,
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                child: const Text(
                                                  "Это ваш тур",
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.black87,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              );
                                            }

                                            // 🔹 JOIN + SUBSCRIBE кнопки
                                            return Row(
                                              children: [
                                                // === JOIN ===
                                                Expanded(
                                                  child: FutureBuilder<String>(
                                                    future: (() async {
                                                      final user = FirebaseAuth.instance.currentUser;
                                                      if (user == null) return 'none';

                                                      final reqSnap = await FirebaseDatabase.instance
                                                          .ref('requests/${widget.tourId}/${user.uid}')
                                                          .get();
                                                      if (reqSnap.exists) {
                                                        final status =
                                                            reqSnap.child('status').value as String? ??
                                                                'pending';
                                                        if (status == 'accepted') return 'accepted';
                                                        if (status == 'pending') return 'pending';
                                                      }

                                                      final plannedSnap = await FirebaseDatabase.instance
                                                          .ref('plannedTours/${user.uid}/${widget.tourId}')
                                                          .get();
                                                      if (plannedSnap.exists) return 'accepted';

                                                      return 'none';
                                                    })(),
                                                    builder: (context, snap) {
                                                      if (snap.connectionState == ConnectionState.waiting) {
                                                        return _buildButton('Загрузка...', Colors.grey,
                                                            disabled: true);
                                                      }

                                                      final joinStatus = snap.data ?? 'none';
                                                      String joinText = 'Join';
                                                      Color joinColor = Colors.lightBlueAccent;
                                                      bool joinDisabled = false;

                                                      switch (joinStatus) {
                                                        case 'pending':
                                                          joinText = 'Запрос отправлен';
                                                          joinColor = Colors.grey;
                                                          joinDisabled = true;
                                                          break;
                                                        case 'accepted':
                                                          joinText = 'Вы участвуете';
                                                          joinColor = Colors.green; // ✅ теперь зелёный
                                                          joinDisabled = true;
                                                          break;
                                                      }

                                                      return _buildButton(joinText, joinColor,
                                                          disabled: joinDisabled, onTap: _joinTour);
                                                    },
                                                  ),
                                                ),

                                                const SizedBox(width: 12),

                                                // === SUBSCRIBE ===
                                                Expanded(
                                                  child: FutureBuilder<String>(
                                                    future: _checkFriendshipStatus(widget.organizerId),
                                                    builder: (context, snap) {
                                                      if (snap.connectionState == ConnectionState.waiting) {
                                                        return _buildButton('Загрузка...', Colors.grey,
                                                            disabled: true);
                                                      }

                                                      final status = snap.data ?? 'none';
                                                      String buttonText = 'Subscribe';
                                                      Color buttonColor = Colors.lightBlueAccent;
                                                      bool disabled = false;

                                                      switch (status) {
                                                        case 'friends':
                                                          buttonText = 'Вы уже друзья';
                                                          buttonColor = Colors.green; // ✅ зелёный
                                                          disabled = true;
                                                          break;
                                                        case 'requested':
                                                          buttonText = 'Запрос отправлен';
                                                          buttonColor = Colors.grey; // ⏳ серый
                                                          disabled = true;
                                                          break;
                                                      }

                                                      return _buildButton(buttonText, buttonColor,
                                                          disabled: disabled, onTap: () async {
                                                            final user = FirebaseAuth.instance.currentUser;
                                                            if (user == null) return;
                                                            final userName = await _getUserName();

                                                            await FirebaseDatabase.instance
                                                                .ref(
                                                                'friendRequests/${widget.organizerId}/${user.uid}')
                                                                .set({
                                                              'from': user.uid,
                                                              'userName': userName ?? 'Без имени',
                                                              'photoUrl': user.photoURL ?? '',
                                                              'timestamp': DateTime.now().toIso8601String(),
                                                              'status': 'pending',
                                                            });

                                                            ScaffoldMessenger.of(context).showSnackBar(
                                                              const SnackBar(content: Text('Запрос отправлен')),
                                                            );
                                                            setState(() {});
                                                          });
                                                    },
                                                  ),
                                                ),
                                              ],
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  )
                                  ,

                                ],
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Аватар + имя
        Positioned(
          top: 120,
          left: 0,
          right: 0,
          child: Column(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundColor: Colors.white,
                child: CircleAvatar(
                  radius: 47,
                  backgroundImage: NetworkImage(widget.avatarUrl),
                ),
              ),
              const SizedBox(height: 6),
              FutureBuilder<Map<String, String>>(
                future: _fetchGuideInfo(widget.organizerId), // ✅ передаем organizerId
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Text('Загрузка...');
                  }
                  if (!snapshot.hasData) {
                    // если данных нет — используем имя, сохраненное при создании
                    return Text("${widget.guideName} ${widget.guideSurname}");
                  }
                  final data = snapshot.data!;
                  final name = data['name'] ?? widget.guideName;
                  final surname = data['surname'] ?? widget.guideSurname;
                  return Text(
                    "$name $surname",
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  );
                },
              ),

            ],
          ),
        ),

        // ⭐ рейтинг
        Positioned(
          top: 180,
          left: 16,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 22),
                  Text(
                    " ${widget.rating}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              Text(
                "(${widget.reviews} reviews)",
                style: const TextStyle(fontSize: 12, color: Colors.black54),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 🔹 Timeline item
class RouteTimelineItem extends StatelessWidget {
  final String date;
  final String time;
  final String country;
  final String place;

  const RouteTimelineItem({
    super.key,
    required this.date,
    required this.time,
    required this.country,
    required this.place,
  });

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Дата/время
          SizedBox(
            width: 70,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  date,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Colors.white,
                  ),
                ),
                if (time.isNotEmpty)
                  Text(
                    time,
                    style: const TextStyle(color: Colors.white70, fontSize: 11),
                  ),
              ],
            ),
          ),

          // Линия + кружок
          Column(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
              Expanded(child: Container(width: 2, color: Colors.white54)),
            ],
          ),
          const SizedBox(width: 8),

          // Страна + место
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  country,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Colors.white,
                  ),
                ),
                Text(
                  place,
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
Future<String> _checkFriendshipStatus(String receiverId) async {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null) return 'none';

  final ref = FirebaseDatabase.instance.ref();

  final friendSnap = await ref.child('users/${user.uid}/friends/$receiverId').get();
  if (friendSnap.exists) return 'friends';

  final reqSnap = await ref.child('friendRequests/$receiverId/${user.uid}').get();
  if (reqSnap.exists) return 'requested';

  return 'none';
}
Widget _buildButton(String text, Color color,
    {bool disabled = false, VoidCallback? onTap}) {
  return ElevatedButton(
    onPressed: disabled ? null : onTap,
    style: ButtonStyle(
      // всегда возвращаем переданный цвет как фон (даже для disabled)
      backgroundColor: MaterialStateProperty.resolveWith<Color?>(
            (states) => color,
      ),
      // текст (foreground) — всегда белый, чтобы не было проблем с контрастом
      foregroundColor: MaterialStateProperty.resolveWith<Color?>(
            (states) => Colors.white,
      ),
      minimumSize: MaterialStateProperty.all(const Size(double.infinity, 36)),
      shape: MaterialStateProperty.all(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      elevation: MaterialStateProperty.all(3),
    ),
    child: Text(
      text,
      style: const TextStyle(
        fontWeight: FontWeight.bold,
        color: Colors.white,
        fontSize: 12,
      ),
    ),
  );
}
int? _calculateDuration(String dateRange) {
  if (dateRange.trim().isEmpty) return null;
  try {
    final parts = dateRange.split("—");
    if (parts.length != 2) return null;

    final start = DateTime.tryParse(parts[0].trim());
    final end = DateTime.tryParse(parts[1].trim());

    if (start == null || end == null) return null;

    return end.difference(start).inDays + 1; // включая последний день
  } catch (e) {
    return null;
  }
}

