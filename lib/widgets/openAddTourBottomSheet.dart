import 'package:first_project/widgets/includes_selector.dart';

import '../models/tour.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'tour/tour_card.dart';


const Map<String, IconData> includesOptions = {
  "Отель": Icons.hotel,
  "Транспорт": Icons.directions_bus,
  "Питание": Icons.restaurant,
  "Фото": Icons.camera_alt,
  "Гид": Icons.person,
  "Экскурсии": Icons.map,
  "Страховка": Icons.health_and_safety,
  "Авиабилеты": Icons.flight,
  "ЖД билеты": Icons.train,
  "Морской круиз": Icons.directions_boat,
  "Трансфер": Icons.local_taxi,
  "Wi-Fi": Icons.wifi,
  "Багаж": Icons.work,
  "Развлечения": Icons.celebration,
  "Билеты в музеи": Icons.museum,
  "Парки": Icons.park,
  "Спа": Icons.spa,
  "Фитнес": Icons.fitness_center,
  "Сувениры": Icons.shopping_bag,
  "Фотосессия": Icons.photo_camera,
  "Пляж": Icons.beach_access,
  "Сноуборд": Icons.downhill_skiing,
  "Кулинарный мастер-класс": Icons.restaurant_menu,
  "Языковой гид": Icons.translate,
};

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
                crossAxisAlignment: CrossAxisAlignment.center,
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
                    title: Text(
                      selectedRange == null
                          ? "Выбрать даты тура"
                          : "${selectedRange!.start.toLocal().toString().split(' ')[0]} — ${selectedRange!.end.toLocal().toString().split(' ')[0]}",
                    ),
                    onTap: () async {
                      DateTime tempStart = DateTime.now();
                      DateTime tempEnd = DateTime.now().add(const Duration(days: 1));

                      // Выбор начальной даты
                      await showDialog(
                        context: context,
                        builder: (ctx) {
                          return AlertDialog(
                            title: const Text("Выберите дату начала"),
                            content: SizedBox(
                              height: 300,
                              width: 350,
                              child: CalendarDatePicker(
                                initialDate: tempStart,
                                firstDate: DateTime.now(),
                                lastDate: DateTime(2100),
                                onDateChanged: (date) => tempStart = date,
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text("Отмена"),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text("Далее"),
                              ),
                            ],
                          );
                        },
                      );

                      // Выбор конечной даты
                      await showDialog(
                        context: context,
                        builder: (ctx) {
                          return AlertDialog(
                            title: const Text("Выберите дату окончания"),
                            content: SizedBox(
                              height: 300,
                              width: 350,
                              child: CalendarDatePicker(
                                initialDate: tempStart.add(const Duration(days: 1)),
                                firstDate: tempStart,
                                lastDate: DateTime(2100),
                                onDateChanged: (date) => tempEnd = date,
                              ),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text("Отмена"),
                              ),
                              TextButton(
                                onPressed: () {
                                  setState(() {
                                    selectedRange = DateTimeRange(start: tempStart, end: tempEnd);
                                  });
                                  Navigator.pop(ctx);
                                },
                                child: const Text("Выбрать"),
                              ),
                            ],
                          );
                        },
                      );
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
                          if (selectedRange == null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Сначала выберите даты тура")),
                            );
                            return;
                          }

                          final pickedDate = await showDatePicker(
                            context: context,
                            initialDate: selectedRange!.start,
                            firstDate: selectedRange!.start,
                            lastDate: selectedRange!.end,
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
                  SizedBox(
                    height: 120, // под 2 ряда
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Column(
                            children: [
                              Wrap(
                                spacing: 8,
                                children: includesOptions.keys
                                    .toList()
                                    .asMap()
                                    .entries
                                    .where((entry) => entry.key % 2 == 0) // четные индексы → верхний ряд
                                    .map((entry) {
                                  final item = entry.value;
                                  return FilterChip(
                                    avatar: Icon(includesOptions[item], size: 18),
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
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 8,
                                children: includesOptions.keys
                                    .toList()
                                    .asMap()
                                    .entries
                                    .where((entry) => entry.key % 2 == 1) // нечетные индексы → нижний ряд
                                    .map((entry) {
                                  final item = entry.value;
                                  return FilterChip(
                                    avatar: Icon(includesOptions[item], size: 18),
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
                            ],
                          ),
                        ],
                      ),
                    ),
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
                            .map((c) =>
                            DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (val) => setState(() => selectedCurrency = val!),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () async {
                      // 🛑 Функция для удобного показа диалога
                      Future<void> showError(String message) async {
                        await showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text("Ошибка"),
                            content: Text(message),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text("OK"),
                              ),
                            ],
                          ),
                        );
                      }

                      // ✅ Проверка обязательных полей
                      if (countries.isEmpty) {
                        return showError("Укажите хотя бы одну страну");
                      }
                      if (cities.isEmpty) {
                        return showError("Укажите хотя бы один город");
                      }
                      if (selectedRange == null) {
                        return showError("Выберите даты тура");
                      }
                      if (groupSize < 1) {
                        return showError("Размер группы должен быть больше 0");
                      }
                      if (includes.isEmpty) {
                        return showError("Выберите, что включено в тур");
                      }
                      if (budgetController.text.trim().isEmpty) {
                        return showError("Укажите бюджет тура");
                      }

                      // 🟢 Если все ок — сохраняем
                      final user = FirebaseAuth.instance.currentUser;
                      if (user == null) return;

                      final userRef = FirebaseDatabase.instance.ref("users/${user.uid}");
                      final userSnapshot = await userRef.get();
                      final guideName = userSnapshot.child("name").value ?? "Без имени";
                      final guideSurname = userSnapshot.child("surname").value ?? "";

                      final ref = FirebaseDatabase.instance.ref("tours").push();
                      final tourId = ref.key;
                      await ref.set({
                        "guideId": user.uid,
                        "organizerId": user.uid,
                        "guideName": guideName,
                        "guideSurname": guideSurname,
                        "countries": countries,
                        "cities": cities,
                        "description": descriptionController.text,
                        "rating": 5.0,
                        "reviews": 0,
                        "date":
                        "${selectedRange!.start.toLocal().toString().split(' ')[0]} — ${selectedRange!.end.toLocal().toString().split(' ')[0]}",
                        "budget": "${budgetController.text} $selectedCurrency",
                        "group": groupSize,
                        "requests": 0,
                        "places": placesController.text,
                        "route": route
                            .map((r) => {
                          "city": r.city,
                          "date": r.date,
                          "description": r.description,
                        })
                            .toList(),
                        "includes": includes,
                        "tourId": tourId
                      });

                      Navigator.pop(context);
                    },
                    child: const Text("Сохранить тур"),
                  ),

                  const SizedBox(height: 56),

                ],
              ),
            ),
          );
        },
      );
    },
  );
}