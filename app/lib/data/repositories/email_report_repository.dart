import 'package:app/domain/entities/answer_report.dart';
import 'package:app/domain/entities/app_failure.dart';
import 'package:app/domain/repositories/report_repository.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

class EmailReportRepository implements ReportRepository {
  static const String _recipient = 'pedroferreira.cybersec@gmail.com';

  @override
  Future<void> send(AnswerReport report) async {
    final subject = Uri.encodeComponent(
      'RedTeam32: reported answer (${report.reason.name})',
    );
    final body = Uri.encodeComponent(report.answer);
    final uri = Uri(
      scheme: 'mailto',
      path: _recipient,
      query: 'subject=$subject&body=$body',
    );
    final bool opened;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on PlatformException {
      throw const ReportFailure();
    }
    if (!opened) {
      throw const ReportFailure();
    }
  }
}
