ExportService.generateMemberStatementPdf(
member: user,
payments: provider.paymentRequests,
loans: provider.loanRequests,
);
},
icon: const Icon(Icons.download_rounded),
label: Text(isAm ? 'የሂሳብ መግለጫ በ PDF አውርድ' : 'Download Statement (PDF)'),
),
const SizedBox(height: 20),
Text(
isAm ? 'የክፍያ እና ቁጠባ ታሪክ' : 'Transaction History',
style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
),
const SizedBox(height: 10),
if (myPayments.isEmpty)
Center(
child: Padding(
padding: const EdgeInsets.all(24),
child: Text(
isAm ? 'እስካሁን የተመዘገበ ክፍያ የለም' : 'No transactions recorded yet',
style: const TextStyle(color: AppTheme.textMuted),
),
),
)
else
...myPayments.map(
(p) => Card(
margin: const EdgeInsets.only(bottom: 10),
child: ListTile(
leading: Icon(
p.isApproved ? Icons.check_circle : Icons.hourglass_top_rounded,
color: p.isApproved ? AppTheme.success : AppTheme.gold,
),
title: Text('${_formatPaymentType(p.type, isAm)} - ${fmt.format(p.amount)} ETB'),
subtitle: Text('${p.date} | Ref: ${p.receiptNo}'),
trailing: Text(
p.isApproved ? (isAm ? 'ጸድቋል' : 'Approved') : (isAm ? 'በመጠባበቅ ላይ' : 'Pending'),
style: TextStyle(
color: p.isApproved ? AppTheme.success : AppTheme.gold,
fontWeight: FontWeight.bold,
fontSize: 12,
),
),
),
),
),
],
),
);
}
}
class _SummaryRow extends StatelessWidget {
final String label;
final String value;
final bool isHighlight;
const _SummaryRow(this.label, this.value, {this.isHighlight = false});
@override
Widget build(BuildContext context) {
return Padding(
padding: const EdgeInsets.symmetric(vertical: 6),
child: Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 13)),
Text(
value,
style: TextStyle(
fontWeight: FontWeight.bold,
fontSize: 14,
color: isHighlight ? AppTheme.danger : AppTheme.textWhite,
),
),
],
),
);
}
}
