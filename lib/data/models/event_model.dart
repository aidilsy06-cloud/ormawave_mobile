class EventModel {
  final int id;
  final int ormawaId;
  final String ormawaName;
  final String title;
  final String description;
  final String? poster;
  final DateTime date;
  final String location;
  final String? presenceCode;
  final String? lpjFile;
  final String lpjStatus; // 'none', 'pending', 'approved', 'rejected'
  final String? lpjNote;
  final DateTime? lpjUploadedAt;

  EventModel({
    required this.id,
    required this.ormawaId,
    required this.ormawaName,
    required this.title,
    required this.description,
    this.poster,
    required this.date,
    required this.location,
    this.presenceCode,
    this.lpjFile,
    required this.lpjStatus,
    this.lpjNote,
    this.lpjUploadedAt,
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      ormawaId: json['ormawa_id'] is int ? json['ormawa_id'] : int.parse(json['ormawa_id'].toString()),
      ormawaName: json['ormawa_name'] ?? json['ormawa']?['name'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      poster: json['poster'],
      date: json['date'] != null ? DateTime.parse(json['date']) : DateTime.now(),
      location: json['location'] ?? '',
      presenceCode: json['presence_code'],
      lpjFile: json['lpj_file'],
      lpjStatus: json['lpj_status'] ?? 'none',
      lpjNote: json['lpj_note'],
      lpjUploadedAt: json['lpj_uploaded_at'] != null ? DateTime.parse(json['lpj_uploaded_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ormawa_id': ormawaId,
      'title': title,
      'description': description,
      'poster': poster,
      'date': date.toIso8601String(),
      'location': location,
      'presence_code': presenceCode,
      'lpj_file': lpjFile,
      'lpj_status': lpjStatus,
      'lpj_note': lpjNote,
      'lpj_uploaded_at': lpjUploadedAt?.toIso8601String(),
    };
  }
}
