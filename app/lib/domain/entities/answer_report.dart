import 'package:app/domain/entities/report_reason.dart';

class AnswerReport {
  final String answer;
  final ReportReason reason;

  const AnswerReport({required this.answer, required this.reason});
}
