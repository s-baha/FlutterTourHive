import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';

import '../../models/tour.dart';
import '../../widgets/tour_card.dart';
import '../../widgets/app_scaffold.dart';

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
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(15),
          ),
        ),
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
                places: t.places,
                route: t.route,
                includes: t.includes,
                icons: const [Icons.hotel, Icons.breakfast_dining, Icons.tour], // временно
              );
            },
          );
        },
      ),
    );
  }
}
