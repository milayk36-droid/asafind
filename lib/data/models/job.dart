class Job {
  final String id;
  final String title;
  final String company;
  final String location;
  final String category;
  final String employmentType;
  final String workMode;
  final String description;
  final String applyUrl;
  final String source;
  final bool isActive;
  final DateTime? createdAt;
  final String? salary;

  const Job({
    required this.id,
    required this.title,
    required this.company,
    required this.location,
    required this.category,
    required this.employmentType,
    required this.workMode,
    required this.description,
    required this.applyUrl,
    required this.source,
    required this.isActive,
    this.createdAt,
    this.salary,
  });

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      company: (json['company'] ?? 'ONG / Entreprise').toString(),
      location: (json['location'] ?? 'Madagascar').toString(),
      category: (json['category'] ?? 'Emploi').toString(),
      employmentType: (json['employment_type'] ?? '').toString(),
      workMode: (json['work_mode'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
      applyUrl: (json['apply_url'] ?? '').toString(),
      source: (json['source'] ?? '').toString(),
      isActive: json['is_active'] == true,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      salary: json['salary']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'company': company,
      'location': location,
      'category': category,
      'employment_type': employmentType,
      'work_mode': workMode,
      'description': description,
      'apply_url': applyUrl,
      'source': source,
      'is_active': isActive,
      'salary': salary,
    };
  }
}
