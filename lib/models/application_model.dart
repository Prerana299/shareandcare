class ApplicationModel {
  final String id;
  final String userId;
  final String name;
  final String email;
  final String branch;
  final String cgpa;
  final String companyId;
  final String companyName;
  final String resumeUrl;
  final DateTime? timestamp;

  ApplicationModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.email,
    required this.branch,
    required this.cgpa,
    required this.companyId,
    required this.companyName,
    required this.resumeUrl,
    required this.timestamp,
  });

  factory ApplicationModel.fromMap(String id, Map<String, dynamic> data) {
    return ApplicationModel(
      id: id,
      userId: data["userId"] ?? "",
      name: data["name"] ?? "",
      email: data["email"] ?? "",
      branch: data["branch"] ?? "",
      cgpa: data["cgpa"] ?? "",
      companyId: data["companyId"] ?? "",
      companyName: data["companyName"] ?? "",
      resumeUrl: data["resumeUrl"] ?? "",
      timestamp: data["timestamp"] != null
          ? (data["timestamp"] as dynamic).toDate()
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      "userId": userId,
      "name": name,
      "email": email,
      "branch": branch,
      "cgpa": cgpa,
      "companyId": companyId,
      "companyName": companyName,
      "resumeUrl": resumeUrl,
      "timestamp": timestamp,
    };
  }
}