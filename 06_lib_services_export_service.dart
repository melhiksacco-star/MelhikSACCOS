import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'sacco_models.dart';

class ExportService {
  static Future<File> exportMembersToCsv(List<Member> members) async {
    final buffer = StringBuffer();
    buffer.writeln('Member ID,Full Name,Gender,Age,Phone,Address,Savings Balance,Share Capital,Beneficiary Name,Beneficiary Phone');

    for (final m in members) {
      final benName = m.beneficiary?.fullName ?? 'N/A';
      final benPhone = m.beneficiary?.phone ?? 'N/A';
      buffer.writeln(
        '"${m.id}","${m.fullName}","${m.gender}",${m.age},"${m.phone}","${m.address}",${m.savingsBalance.toStringAsFixed(2)},${m.shareCapital.toStringAsFixed(2)},"$benName","$benPhone"',
      );
    }

    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/sacco_members_${DateTime.now().millisecondsSinceEpoch}.csv');
    return file.writeAsString(buffer.toString(), encoding: utf8);
  }

  static Future<File> exportTransactionsToCsv(List<SaccoTransaction> transactions) async {
    final buffer = StringBuffer();
    buffer.writeln('Transaction ID,Member ID,Member Name,Type,Amount,Date,Description');

    for (final t in transactions) {
      buffer.writeln(
        '"${t.id}","${t.memberId}","${t.memberName}","${t.type.name}",${t.amount.toStringAsFixed(2)},"${t.date.toIso8601String()}","${t.description}"',
      );
    }

    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/sacco_transactions_${DateTime.now().millisecondsSinceEpoch}.csv');
    return file.writeAsString(buffer.toString(), encoding: utf8);
  }

  static Future<File> exportLoansToCsv(List<Loan> loans) async {
    final buffer = StringBuffer();
    buffer.writeln('Loan ID,Member ID,Member Name,Principal,Interest Rate (%),Duration (Months),Total Repayable,Remaining Balance,Status');

    for (final l in loans) {
      buffer.writeln(
        '"${l.id}","${l.memberId}","${l.memberName}",${l.principalAmount.toStringAsFixed(2)},${l.interestRate},${l.durationMonths},${l.totalRepayable.toStringAsFixed(2)},${l.remainingBalance.toStringAsFixed(2)},"${l.status.name}"',
      );
    }

    final directory = await getApplicationDocumentsDirectory();
    final file = File('${directory.path}/sacco_loans_${DateTime.now().millisecondsSinceEpoch}.csv');
    return file.writeAsString(buffer.toString(), encoding: utf8);
  }
}
