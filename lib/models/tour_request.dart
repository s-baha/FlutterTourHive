// lib/models/tour_request.dart
class TourRequest {
  final String id; // ID пользователя
  final String tourId; // ID тура
  final String name;
  final String message;
  final String avatarUrl;
  final String time;
  final String organizerId;
  final bool isOnline;

  TourRequest({
    required this.id,
    required this.tourId,
    required this.name,
    required this.message,
    required this.avatarUrl,
    required this.time,
    required this.organizerId,
    this.isOnline = false,
  });

  factory TourRequest.fromMap(String id, Map<dynamic, dynamic> map) {
    return TourRequest(
      id: id,
      name: map['userName'] ?? 'Без имени',
      message: map['message'] ?? 'Хочет присоединиться к туру',
      avatarUrl: 'https://i.pravatar.cc/150?u=${map['userId']}',
      isOnline: map['online'] ?? false,
      time: map['timestamp'] ?? '',
      organizerId: map['organizerId'] ?? '',
      tourId: map['tourId'] ?? '',
    );
  }
}
