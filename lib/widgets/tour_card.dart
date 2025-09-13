import 'package:flutter/material.dart';
import 'info_box.dart';
import 'icons_box.dart';
import '../models/tour.dart'; // ✅ используем модель

class TourCard extends StatefulWidget {
  final String guideName;
  final String guideSurname;
  final List<String> countries; // 🔹 список стран
  final List<String> cities;
  final String description;
  final double rating;
  final int reviews;
  final String date;
  final String budget;
  final String group;
  final String places;

  /// 🔹 новые параметры
  final List<RouteTimelineItemData> route; // ✅ берём из models/tour.dart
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
    required this.places,
    required this.route,
    required this.includes,
    required this.icons,
    this.imageUrl = "https://picsum.photos/400", // 🔹 дефолт
    this.avatarUrl = "https://i.pravatar.cc/150?img=12", // 🔹 дефолт
  });

  @override
  State<TourCard> createState() => _TourCardState();
}

class _TourCardState extends State<TourCard>
    with SingleTickerProviderStateMixin {
  bool isExpanded = false;
  bool showFullIncludes = false;
  bool showFullRoute = false;

  @override
  Widget build(BuildContext context) {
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
                      "Date: ${widget.date}",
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
                          child: buildInfoBox(
                            Icons.group,
                            "Group: ${widget.group}",
                            borderColor: Colors.purple,
                          ),
                        ),
                      ],
                    ),

                    buildInfoBox(
                      Icons.place,
                      "Places: ${widget.places}",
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
                              fontSize: 20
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
                                            child: Text("^ $inc"),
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
                                        child: ElevatedButton(
                                          onPressed: () {},
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: Colors.blue,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                          child: const Text("Join"),
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: () {},
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                Colors.lightBlueAccent,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                          ),
                                          child: const Text("Subscribe"),
                                        ),
                                      ),
                                    ],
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
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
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
