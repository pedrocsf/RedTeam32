import 'package:app/domain/entities/answer_report.dart';

abstract interface class ReportRepository {
  Future<void> send(AnswerReport report);
}
