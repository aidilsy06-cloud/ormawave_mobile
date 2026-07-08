class OrmawaModel {
  final int id;
  final String name;
  final String? logo;
  final String description;
  final String vision;
  final String mission;
  final String? structure; // String description or image URL
  final String contact;
  final String? memberStatus; // 'pending', 'approved', 'rejected', or null (not registered)
  final bool recruitmentOpen;
  final String? recruitmentDescription;

  OrmawaModel({
    required this.id,
    required this.name,
    this.logo,
    required this.description,
    required this.vision,
    required this.mission,
    this.structure,
    required this.contact,
    this.memberStatus,
    required this.recruitmentOpen,
    this.recruitmentDescription,
  });

  factory OrmawaModel.fromJson(Map<String, dynamic> json) {
    return OrmawaModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      logo: json['logo'],
      description: json['description'] ?? '',
      vision: json['vision'] ?? '',
      mission: json['mission'] ?? '',
      structure: json['structure'],
      contact: json['contact'] ?? '',
      memberStatus: json['member_status'], // custom field returned by API based on user session
      recruitmentOpen: json['recruitment_open'] == true || json['recruitment_open'] == 1,
      recruitmentDescription: json['recruitment_description'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'logo': logo,
      'description': description,
      'vision': vision,
      'mission': mission,
      'structure': structure,
      'contact': contact,
      'member_status': memberStatus,
      'recruitment_open': recruitmentOpen ? 1 : 0,
      'recruitment_description': recruitmentDescription,
    };
  }

  bool get isRegistered => memberStatus != null;
  bool get isApproved => memberStatus == 'approved';
  bool get isPending => memberStatus == 'pending';
}
