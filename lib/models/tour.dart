class Tour {
  final String guideName;
  final String guideSurname;
  final List<String> countries;
  final List<String> cities;
  final String description;
  final double rating;
  final int reviews;
  final String date;
  final String budget;
  final String group;
  final String places;
  final List<RouteTimelineItemData> route;
  final List<String> includes;

  Tour({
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
  });

  factory Tour.fromJson(Map<dynamic, dynamic> json) {
    return Tour(
      guideName: json['guideName'] ?? '',
      guideSurname: json['guideSurname'] ?? '',
      countries: List<String>.from(json['countries'] ?? []),
      cities: List<String>.from(json['cities'] ?? []),
      description: json['description'] ?? '',
      rating: (json['rating'] ?? 0).toDouble(),
      reviews: (json['reviews'] ?? 0) as int,
      date: json['date'] ?? '',
      budget: json['budget'] ?? '',
      group: json['group'] ?? '',
      places: json['places'] ?? '',
      route: (json['route'] as List<dynamic>? ?? [])
          .map((e) => RouteTimelineItemData.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
      includes: List<String>.from(json['includes'] ?? []),
    );
  }
}

class RouteTimelineItemData {
  final String city;
  final String date;
  final String description;

  RouteTimelineItemData({
    required this.city,
    required this.date,
    required this.description,
  });

  factory RouteTimelineItemData.fromJson(Map<String, dynamic> json) {
    return RouteTimelineItemData(
      city: json['city'] ?? '',
      date: json['date'] ?? '',
      description: json['description'] ?? '',
    );
  }
}

