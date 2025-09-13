import '../models/tour.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'tour_card.dart';

void openAddTourBottomSheet(BuildContext context, Function(TourCard) onAdd) {
  final TextEditingController countryController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController budgetController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController placesController = TextEditingController();
  final TextEditingController routeCityController = TextEditingController();
  final TextEditingController routeDescController = TextEditingController();

  List<String> countries = [];
  List<String> cities = [];
  List<RouteTimelineItemData> route = [];
  List<String> includes = [];
  DateTimeRange? selectedRange;
  int groupSize = 5;
  String selectedCurrency = "USD";

  final Map<String, IconData> includesOptions = {
    "Отель": Icons.hotel,
    "Транспорт": Icons.directions_bus,
    "Питание": Icons.restaurant,
    "Фото": Icons.camera_alt,
    "Гид": Icons.person,
  };

  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
              left: 16,
              right: 16,
              top: 16,
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // 📝 Описание тура
                  TextField(
                    controller: descriptionController,
                    decoration: const InputDecoration(labelText: "Описание тура"),
                    maxLines: 3,
                  ),

                  const SizedBox(height: 12),

                  // 🏳 Страны
                  Wrap(
                    spacing: 8,
                    children: [
                      for (var c in countries)
                        Chip(
                          label: Text(c),
                          onDeleted: () => setState(() => countries.remove(c)),
                        ),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: countryController,
                              decoration: const InputDecoration(labelText: "Страна"),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: () {
                              if (countryController.text.isNotEmpty) {
                                setState(() {
                                  countries.add(countryController.text);
                                  countryController.clear();
                                });
                              }
                            },
                          )
                        ],
                      ),
                    ],
                  ),

                  // 🌆 Города
                  Wrap(
                    spacing: 8,
                    children: [
                      for (var c in cities)
                        Chip(
                          label: Text(c),
                          onDeleted: () => setState(() => cities.remove(c)),
                        ),
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: cityController,
                              decoration: const InputDecoration(labelText: "Город"),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: () {
                              if (cityController.text.isNotEmpty) {
                                setState(() {
                                  cities.add(cityController.text);
                                  cityController.clear();
                                });
                              }
                            },
                          )
                        ],
                      ),
                    ],
                  ),

                  // 📅 Даты
                  ListTile(
                    leading: const Icon(Icons.date_range),
                    title: Text(selectedRange == null
                        ? "Выбрать даты тура"
                        : "${selectedRange!.start.toLocal().toString().split(' ')[0]} — ${selectedRange!.end.toLocal().toString().split(' ')[0]}"),
                    onTap: () async {
                      final picked = await showDateRangePicker(
                        context: context,
                        firstDate: DateTime.now(),
                        lastDate: DateTime(2100),
                      );
                      if (picked != null) {
                        setState(() => selectedRange = picked);
                      }
                    },
                  ),

                  // 🧭 Маршрут
                  const SizedBox(height: 12),
                  Text("Маршрут", style: Theme.of(context).textTheme.titleMedium),
                  for (var r in route)
                    ListTile(
                      title: Text("${r.city} (${r.date})"),
                      subtitle: Text(r.description),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => setState(() => route.remove(r)),
                      ),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: routeCityController,
                          decoration: const InputDecoration(labelText: "Город маршрута"),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_location_alt),
                        onPressed: () async {
                          final pickedDate = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime.now(),
                            lastDate: DateTime(2100),
                          );
                          if (pickedDate != null &&
                              routeCityController.text.isNotEmpty) {
                            showDialog(
                              context: context,
                              builder: (ctx) {
                                return AlertDialog(
                                  title: const Text("Описание"),
                                  content: TextField(
                                    controller: routeDescController,
                                    decoration: const InputDecoration(
                                      hintText: "Чем займётесь?",
                                    ),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        setState(() {
                                          route.add(RouteTimelineItemData(
                                            city: routeCityController.text,
                                            date:
                                            "${pickedDate.day}.${pickedDate.month}",
                                            description: routeDescController.text,
                                          ));
                                          routeCityController.clear();
                                          routeDescController.clear();
                                        });
                                        Navigator.pop(ctx);
                                      },
                                      child: const Text("Сохранить"),
                                    ),
                                  ],
                                );
                              },
                            );
                          }
                        },
                      ),
                    ],
                  ),

                  // 🏛 Достопримечательности
                  TextField(
                    controller: placesController,
                    decoration: const InputDecoration(labelText: "Достопримечательности"),
                  ),

                  // 👥 Группа
                  Row(
                    children: [
                      const Text("Группа:"),
                      IconButton(
                        icon: const Icon(Icons.remove),
                        onPressed: () => setState(() {
                          if (groupSize > 1) groupSize--;
                        }),
                      ),
                      Text("$groupSize"),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () => setState(() => groupSize++),
                      ),
                    ],
                  ),

                  // ✅ Что включено
                  Wrap(
                    spacing: 8,
                    children: includesOptions.keys.map((item) {
                      return FilterChip(
                        avatar: Icon(includesOptions[item]),
                        label: Text(item),
                        selected: includes.contains(item),
                        onSelected: (sel) {
                          setState(() {
                            sel ? includes.add(item) : includes.remove(item);
                          });
                        },
                      );
                    }).toList(),
                  ),

                  // 💵 Бюджет и валюта
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: budgetController,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(labelText: "Бюджет"),
                        ),
                      ),
                      const SizedBox(width: 8),
                      DropdownButton<String>(
                        value: selectedCurrency,
                        items: ["USD", "EUR", "KZT"]
                            .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (val) => setState(() => selectedCurrency = val!),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () async {
                      final user = FirebaseAuth.instance.currentUser;
                      if (user == null) return;

                      // получаем имя и фамилию гида из users/{uid}
                      final userRef = FirebaseDatabase.instance.ref("users/${user.uid}");
                      final userSnapshot = await userRef.get();
                      final guideName = userSnapshot.child("name").value ?? "Без имени";
                      final guideSurname = userSnapshot.child("surname").value ?? "";

                      // создаём запись в tours
                      final ref = FirebaseDatabase.instance.ref("tours").push();
                      await ref.set({
                        "guideId": user.uid,
                        "guideName": guideName,
                        "guideSurname": guideSurname,
                        "countries": countries,
                        "cities": cities,
                        "description": descriptionController.text,
                        "rating": 0.0,
                        "reviews": 0,
                        "date": selectedRange == null
                            ? ""
                            : "${selectedRange!.start.toLocal().toString().split(' ')[0]} — ${selectedRange!.end.toLocal().toString().split(' ')[0]}",
                        "budget": "${budgetController.text} $selectedCurrency",
                        "group": "$groupSize человек",
                        "places": placesController.text,
                        "route": route.map((r) => {
                          "city": r.city,
                          "date": r.date,
                          "description": r.description,
                        }).toList(),
                        "includes": includes,
                      });

                      Navigator.pop(context);
                    },
                    child: const Text("Сохранить тур"),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
