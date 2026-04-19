class AnswerModel {
  String answer;
  String answeredBy;

  AnswerModel({
    required this.answer,
    required this.answeredBy,
  });

  factory AnswerModel.fromMap(Map<String, dynamic> map) {
    return AnswerModel(
      answer: map['answer'],
      answeredBy: map['answeredBy'],
    );
  }
}