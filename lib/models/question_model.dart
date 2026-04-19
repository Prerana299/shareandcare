class QuestionModel {
  String id;
  String question;
  String subject;

  QuestionModel({
    required this.id,
    required this.question,
    required this.subject,
  });

  factory QuestionModel.fromMap(Map<String, dynamic> map, String id) {
    return QuestionModel(
      id: id,
      question: map['question'],
      subject: map['subject'],
    );
  }
}