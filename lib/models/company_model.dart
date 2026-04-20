class CompanyModel {
  final String id;
  final String name;
  final String description;
  final String role;
  final String date;

  CompanyModel({
    required this.id,
    required this.name,
    required this.description,
    required this.role,
    required this.date,
  });

  factory CompanyModel.fromMap(String id, Map<String, dynamic> data) {
    return CompanyModel(
      id: id,
      name: data['name'] ?? '',
      description: data['description'] ?? '',
      role: data['role'] ?? '',
      date: data['date'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "name": name,
      "description": description,
      "role": role,
      "date": date,
    };
  }
}