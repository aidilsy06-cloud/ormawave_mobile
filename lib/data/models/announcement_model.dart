class AnnouncementModel {
  final int id;
  final int ormawaId;
  final String ormawaName;
  final String title;
  final String content;
  final DateTime createdAt;

  AnnouncementModel({
    required this.id,
    required this.ormawaId,
    required this.ormawaName,
    required this.title,
    required this.content,
    required this.createdAt,
  });

  factory AnnouncementModel.fromJson(Map<String, dynamic> json) {
    return AnnouncementModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      ormawaId: json['ormawa_id'] is int ? json['ormawa_id'] : int.parse(json['ormawa_id'].toString()),
      ormawaName: json['ormawa_name'] ?? json['ormawa']?['name'] ?? '',
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      createdAt: json['created_at'] != null 
          ? DateTime.parse(json['created_at']) 
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ormawa_id': ormawaId,
      'title': title,
      'content': content,
      'created_at': createdAt.toIso8601String(),
    };
  }
}
