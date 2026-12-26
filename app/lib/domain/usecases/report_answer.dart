import 'package:app/domain/entities/answer_report.dart';
import 'package:app/domain/repositories/report_repository.dart';

class ReportAnswer {
  final ReportRepository _repository;

  const ReportAnswer(this._repository);

  Future<void> call(AnswerReport report) => _repository.send(report);
}
