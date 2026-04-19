class NoteModel {
  String id;
  String title;
  String subject;
  String fileUrl;

  NoteModel({
    required this.id,
    required this.title,
    required this.subject,
    required this.fileUrl,
  });

  factory NoteModel.fromMap(Map<String, dynamic> map, String id) {
    return NoteModel(
      id: id,
      title: map['title'],
      subject: map['subject'],
      fileUrl: map['fileUrl'],
    );
  }
}