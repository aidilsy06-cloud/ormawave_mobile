class PresenceModel {
  final int id;
  final int eventId;
  final String eventName;
  final int userId;
  final String userName;
  final String userNim;
  final DateTime presenceTime;

  PresenceModel({
    required this.id,
    required this.eventId,
    required this.eventName,
    required this.userId,
    required this.userName,
    required this.userNim,
    required this.presenceTime,
  });

  factory PresenceModel.fromJson(Map<String, dynamic> json) {
    return PresenceModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      eventId: json['event_id'] is int ? json['event_id'] : int.parse(json['event_id'].toString()),
      eventName: json['event_name'] ?? json['event']?['title'] ?? '',
      userId: json['user_id'] is int ? json['user_id'] : int.parse(json['user_id'].toString()),
      userName: json['user']?['name'] ?? '',
      userNim: json['user']?['nim']?.toString() ?? '',
      presenceTime: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'event_id': eventId,
      'user_id': userId,
      'created_at': presenceTime.toIso8601String(),
    };
  }
}
