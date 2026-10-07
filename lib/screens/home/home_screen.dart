import 'package:firebase_database/firebase_database.dart';
import 'package:first_project/screens/notifications/notifications_screen.dart';
import 'package:flutter/material.dart';
import '../../models/tour.dart';
import '../../widgets/tour/tour_card.dart';
import '../../widgets/openAddTourBottomSheet.dart';
import '../../widgets/app_scaffold.dart';
import 'package:badges/badges.dart' as badges;

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<List<Tour>> _fetchTours() async {
    final ref = FirebaseDatabase.instance.ref("tours");
    final snapshot = await ref.get();

    if (!snapshot.exists) return [];

    final toursMap = snapshot.value as Map<dynamic, dynamic>;
    return toursMap.values
        .map((e) => Tour.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      currentIndex: 0,
      appBar: AppBar(
        title: const Text("TourHive"),
        backgroundColor: const Color(0xffD9D9D9),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(15)),
        ),

        actions: [
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: notificationsStream(),
            builder: (context, snapshot) {
              final count = snapshot.data?.length ?? 0;
              return IconButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                  );
                },
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(Icons.notifications),
                    if (count > 0)
                      Positioned(
                        right: -6,
                        top: -6,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 1),
                          ),
                          child: Text(
                            '$count',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white, fontSize: 11),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      child: FutureBuilder<List<Tour>>(
        future: _fetchTours(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text("Ошибка: ${snapshot.error}"));
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("Нет туров"));
          }

          final tours = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: tours.length,
            itemBuilder: (context, index) {
              final t = tours[index];
              return TourCard(
                guideName: t.guideName,
                guideSurname: t.guideSurname,
                countries: t.countries,
                cities: t.cities,
                description: t.description,
                rating: t.rating,
                reviews: t.reviews,
                date: t.date,
                budget: t.budget,
                group: t.group,
                requests: t.requests,
                places: t.places,
                route: t.route,
                includes: t.includes,
                icons: t.includes
                    .map((inc) => includesOptions[inc])
                    .where((icon) => icon != null)
                    .cast<IconData>()
                    .toList(),
                organizerId: t.organizerId,
                // ✅ новый параметр из модели тура
                tourId: t.tourId, // ✅ теперь передаём
              );
            },
          );
        },
      ),
    );
  }
}
