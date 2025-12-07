class ExamResultEntity {
  final String mechanicUuid;
  final int score;
  final bool approved;

  ExamResultEntity({
    required this.mechanicUuid,
    required this.score,
    required this.approved,
  });
}
