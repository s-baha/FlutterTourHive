import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class AddTourCard extends StatefulWidget {
  final String tourId;
  final String imageUrl;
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
  final List<RouteItem> route;
  final List<String> includes;
  final List<IconData> icons;
  final String avatarUrl;
  final String guideName;
  final String guideSurname;
  final String organizerId;

  const AddTourCard({
    Key? key,
    this.tourId = '',
    this.imageUrl = 'https://picsum.photos/400',
    this.countries = const ['Country'],
    this.cities = const ['City'],
    this.description = '',
    this.rating = 5.0,
    this.reviews = 0,
    this.date = '',
    this.budget = '',
    this.group = 1,
    this.requests = 0,
    this.places = '',
    this.route = const <RouteItem>[],
    this.includes = const <String>[],
    this.icons = const <IconData>[],
    this.avatarUrl = 'https://i.pravatar.cc/150',
    this.guideName = 'Guide',
    this.guideSurname = '',
    this.organizerId = '',
  }) : super(key: key);

  @override
  State<AddTourCard> createState() => _AddTourCardState();
}

class _AddTourCardState extends State<AddTourCard> {
  bool isExpanded = false;
  bool showFullIncludes = false;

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
                            "Budget: ${widget.budget}",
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
                    buildIconsBox(widget.icons, borderColor: Colors.brown),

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
                            isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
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
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  for (var inc in widget.includes.take(
                                    showFullIncludes ? widget.includes.length : 5,
                                  ))
                                    Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4),
                                      child: Text("- $inc"),
                                    ),
                                  if (widget.includes.length > 5)
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: TextButton(
                                        style: TextButton.styleFrom(
                                          padding: EdgeInsets.zero,
                                          minimumSize: const Size(0, 0),
                                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        onPressed: () {
                                          setState(() => showFullIncludes = !showFullIncludes);
                                        },
                                        child: Text(
                                          showFullIncludes ? "View Less" : "View More",
                                          style: const TextStyle(
                                            color: Colors.blue,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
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
              Text(
                "${widget.guideName} ${widget.guideSurname}",
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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

  int? _calculateDuration(String date) {
    return null;
  }

  Widget buildInfoBox(IconData icon, String text, {required Color borderColor}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: borderColor),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }

  Widget buildIconsBox(List<IconData> icons, {required Color borderColor}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: borderColor),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: icons
            .map((e) => Padding(
          padding: const EdgeInsets.only(right: 6),
          child: Icon(e, color: borderColor),
        ))
            .toList(),
      ),
    );
  }
}

class RouteItem {
  final String date;
  final String city;
  final String description;

  const RouteItem({
    required this.date,
    required this.city,
    required this.description,
  });
}

class RouteTimelineItem extends StatelessWidget {
  final String date;
  final String time;
  final String country;
  final String place;

  const RouteTimelineItem({
    Key? key,
    required this.date,
    required this.time,
    required this.country,
    required this.place,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Text("$date — $country: $place");
  }
}
