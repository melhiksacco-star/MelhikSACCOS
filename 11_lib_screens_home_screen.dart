import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../services/sacco_provider.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  String _toEthiopianDateString(DateTime greg) {
    final a = (14 - greg.month) ~/ 12;
    final y2 = greg.year + 4800 - a;
    final m2 = greg.month + 12 * a - 3;
    final jdn = greg.day + ((153 * m2 + 2) ~/ 5) + 365 * y2 + (y2 ~/ 4) - (y2 ~/ 100) + (y2 ~/ 400) - 32045;

    const jdEpochOffset = 1723856;
    final r = (jdn - jdEpochOffset) % 1461;
    final n = (r % 365) + 365 * (r ~/ 1460);
    final ethYear = 4 * ((jdn - jdEpochOffset) ~/ 1461) + (r ~/ 365) - (r ~/ 1460);
    final ethMonth = (n ~/ 30) + 1;
    final ethDay = (n % 30) + 1;
    return '${ethDay.toString().padLeft(2, '0')}/${ethMonth.toString().padLeft(2, '0')}/$ethYear ዓ.ም';
  }

  void _openPaymentDialog(BuildContext context, String type, String title) {
    final provider = context.read<SaccoProvider>();
    final strings = AppStrings(provider.isAmharic);
    final isAm = provider.isAmharic;

    final amountCtrl = TextEditingController();
    final receiptCtrl = TextEditingController();
    final ethDateCtrl = TextEditingController();
    String? receiptPath;
    String? missingWarning;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: AppTheme.cardNavy,
          title: Text(title, style: const TextStyle(color: AppTheme.gold, fontSize: 17)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton.icon(
                  onPressed: () async {
                    final img = await ImagePicker().pickImage(source: ImageSource.gallery);
                    if (img == null) return;
                    setDialogState(() {
                      receiptPath = img.path;
                      missingWarning = null;
                    });

                    try {
                      final inputImage = InputImage.fromFilePath(img.path);
                      final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
                      final recognized = await recognizer.processImage(inputImage);
                      await recognizer.close();

                      final text = recognized.text;
                      final missing = <String>[];

                      // 1. Receipt Number
                      final refMatch = RegExp(r'\b(FT[A-Z0-9]{8,14}|[A-Z]{2,3}[0-9]{8,14}|[0-9]{10,16})\b').firstMatch(text);
                      if (refMatch != null) {
                        receiptCtrl.text = refMatch.group(0)!;
                      } else {
                        receiptCtrl.clear();
                        missing.add('የደረሰኝ ቁጥር');
                      }

                      // 2. Date
                      final isoMatch = RegExp(r'(20\d{2})[\/\-](\d{1,2})[\/\-](\d{1,2})').firstMatch(text);
                      final dmyMatch = RegExp(r'(\d{1,2})[\/\-](\d{1,2})[\/\-](20\d{2})').firstMatch(text);
                      if (isoMatch != null) {
                        final parsedGreg = DateTime(
                          int.parse(isoMatch.group(1)!),
                          int.parse(isoMatch.group(2)!),
                          int.parse(isoMatch.group(3)!),
                        );
                        ethDateCtrl.text = _toEthiopianDateString(parsedGreg);
                      } else if (dmyMatch != null) {
                        final parsedGreg = DateTime(
                          int.parse(dmyMatch.group(3)!),
                          int.parse(dmyMatch.group(2)!),
                          int.parse(dmyMatch.group(1)!),
                        );
                        ethDateCtrl.text = _toEthiopianDateString(parsedGreg);
                      } else {
                        ethDateCtrl.clear();
                        missing.add('የክፍያ ቀን');
                      }

                      // 3. Net Amount (Total minus Bank Service Charge)
                      double? grossAmount;
                      double serviceCharge = 0.0;

                      final amountMatches = RegExp(r'(?:ETB|Birr|Amount|Transferred)[^\d]*([\d,]+\.\d{2})', caseSensitive: false)
                          .allMatches(text)
                          .toList();
                      if (amountMatches.isNotEmpty) {
                        grossAmount = double.tryParse(amountMatches.first.group(1)!.replaceAll(',', ''));
                      }

                      final chargeMatch = RegExp(r'(?:Charge|Fee|Service|Commission|VAT)[^\d]*([\d,]+\.\d{2})', caseSensitive: false)
                          .firstMatch(text);
                      if (chargeMatch != null) {
                        serviceCharge = double.tryParse(chargeMatch.group(1)!.replaceAll(',', '')) ?? 0.0;
                      }

                      if (grossAmount != null && grossAmount > 0) {
                        final netAmount = (grossAmount - serviceCharge).clamp(0.0, double.infinity);
                        if (type == 'shares') {
                          amountCtrl.text = (netAmount / 1000.0).toStringAsFixed(2);
                        } else {
                          amountCtrl.text = netAmount.toStringAsFixed(2);
                        }
                      } else {
                        amountCtrl.clear();
                        missing.add('የተጣራ የገንዘብ መጠን');
                      }

                      setDialogState(() {
                        if (missing.isNotEmpty) {
                          missingWarning = 'የጎደለ መረጃ፦ ${missing.join('፣ ')}። እባክዎ አሟሉ!';
                        }
                      });
                    } catch (_) {
                      setDialogState(() {
                        missingWarning = 'ደረሰኙን ማንበብ አልተቻለም። እባክዎ አሟሉ!';
                      });
                    }
                  },
                  icon: const Icon(Icons.upload_file, color: AppTheme.gold),
                  label: Text(
                    receiptPath == null
                        ? (isAm ? 'የደረሰኝ Screenshot አስገባ (Auto-Fill)' : 'Upload Receipt (Auto-Fill)')
                        : (isAm ? 'ደረሰኝ ተነቧል እና ተያይዟል ✓' : 'Scanned & Attached ✓'),
                  ),
                ),
                if (missingWarning != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.danger.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppTheme.danger),
                    ),
                    child: Text(
                      missingWarning!,
                      style: const TextStyle(color: AppTheme.danger, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: amountCtrl,
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: type == 'shares'
                        ? (isAm ? 'የሼር ብዛት (የተቆለፈ)' : 'Number of Shares (Locked)')
                        : (isAm ? 'የተጣራ የገንዘብ መጠን (የተቆለፈ)' : 'Net Amount ETB (Locked)'),
                    suffixIcon: const Icon(Icons.lock, color: AppTheme.gold, size: 18),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: ethDateCtrl,
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: isAm ? 'የክፍያ ቀን (ኢትዮጵያ ካሌንደር - የተቆለፈ)' : 'Payment Date (Locked)',
                    suffixIcon: const Icon(Icons.lock, color: AppTheme.gold, size: 18),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: receiptCtrl,
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: isAm ? 'የደረሰኝ / Ref ቁጥር (የተቆለፈ)' : 'Receipt / Transaction No. (Locked)',
                    suffixIcon: const Icon(Icons.lock, color: AppTheme.gold, size: 18),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(strings.close, style: const TextStyle(color: AppTheme.textMuted)),
            ),
            ElevatedButton(
              onPressed: () {
                final missing = <String>[];
                if (amountCtrl.text.trim().isEmpty) missing.add('የገንዘብ መጠን');
                if (ethDateCtrl.text.trim().isEmpty) missing.add('የክፍያ ቀን');
                if (receiptCtrl.text.trim().isEmpty) missing.add('የደረሰኝ ቁጥር');

                if (missing.isNotEmpty) {
                  setDialogState(() {
                    missingWarning = 'የጎደለ መረጃ፦ ${missing.join('፣ ')}። እባክዎ አሟሉ!';
                  });
                  return;
                }

                final rawVal = double.tryParse(amountCtrl.text.trim()) ?? 0;
                if (rawVal <= 0) return;

                final finalAmount = type == 'shares' ? rawVal * 1000.0 : rawVal;
                provider.submitPaymentRequest(
                  type: type,
                  amount: finalAmount,receiptNo: receiptCtrl.text.trim(),
receiptImagePath: receiptPath,
customDate: ethDateCtrl.text.trim(),
);
Navigator.pop(ctx);
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
content: Text(
isAm
? 'የክፍያ ደረሰኝዎ ለአስተዳዳሪ ተልኳል!'
: 'Payment receipt submitted for approval!',
),
backgroundColor: AppTheme.success,
),
);
},
child: Text(strings.submitReceipt),
),
],
),
),
);
}
@override
Widget build(BuildContext context) {
final provider = context.watch();
final strings = AppStrings(provider.isAmharic);
final user = provider.currentUser;
final fmt = NumberFormat('#,##0.00', 'en_US');
if (user == null) return const SizedBox.shrink();
return Scaffold(
appBar: AppBar(
title: Row(
children: [
ClipRRect(
borderRadius: BorderRadius.circular(6),
child: Image.asset(
'assets/logo.png',
width: 30,
height: 30,
fit: BoxFit.cover,
errorBuilder: (_, __, __) => const Icon(
Icons.anchor_rounded,
color: AppTheme.gold,
size: 24,
),
),
),
const SizedBox(width: 8),
Text(
strings.appBrand,
style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold),
),
],
),
actions: [
TextButton(
onPressed: provider.toggleLanguage,
child: Text(strings.shortLangLabel, style: const TextStyle(color: AppTheme.gold)),
),
IconButton(
icon: const Icon(Icons.logout_rounded),
onPressed: () {
provider.logout();
Navigator.of(context).pushReplacement(
MaterialPageRoute(builder: () => const LoginScreen()),
);
},
),
],
),
body: SingleChildScrollView(
padding: const EdgeInsets.all(16),
child: Column(
crossAxisAlignment: CrossAxisAlignment.stretch,
children: [
Text(
'${strings.hello} ${user.firstName} (${user.id})',
style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppTheme.textWhite),
),
const SizedBox(height: 14),
Container(
padding: const EdgeInsets.all(20),
decoration: BoxDecoration(
gradient: const LinearGradient(
colors: [AppTheme.emerald, AppTheme.cardNavyLight],
begin: Alignment.topLeft,
end: Alignment.bottomRight,
),
borderRadius: BorderRadius.circular(18),
border: Border.all(color: AppTheme.gold.withOpacity(0.4)),
),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(strings.regularSavings, style: const TextStyle(color: AppTheme.textWhite, fontSize: 13)),
const SizedBox(height: 8),
Text(
'${fmt.format(user.savings)} ETB',
style: const TextStyle(color: AppTheme.gold, fontSize: 28, fontWeight: FontWeight.bold),
),
const SizedBox(height: 6),
Text(
provider.isAmharic? 'ዓመታዊ 5% ወለድ ግምት: ${fmt.format(user.savingsInterest5Percent)} ብር'
: 'Est. 5% Annual Interest: ${fmt.format(user.savingsInterest5Percent)} ETB',
style: const TextStyle(color: AppTheme.textWhite, fontSize: 12),
),
],
),
),
const SizedBox(height: 14),
Row(
children: [
Expanded(
child: Card(
child: Padding(
padding: const EdgeInsets.all(14),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(strings.sharesLabel, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
const SizedBox(height: 6),
Text(
'${user.sharesCount} (${fmt.format(user.shareValue)} ETB)',
style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.gold),
),
],
),
),
),
),
const SizedBox(width: 10),
Expanded(
child: Card(
child: Padding(
padding: const EdgeInsets.all(14),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(strings.loanCapacityLabel, style: const TextStyle(color: AppTheme.textMuted, fontSize: 12)),
const SizedBox(height: 6),
Text(
'${fmt.format(user.loanCapacity3x)} ETB',
style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: AppTheme.success),
),
],
),
),
),
),
],
),
const SizedBox(height: 20),
Text(
strings.quickServices,
style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.textWhite),
),
const SizedBox(height: 12),
GridView.count(
crossAxisCount: 2,
shrinkWrap: true,
physics: const NeverScrollableScrollPhysics(),
mainAxisSpacing: 10,
crossAxisSpacing: 10,
childAspectRatio: 1.55,
children: [
_ServiceCard(
icon: Icons.savings_outlined,
label: strings.depositSavings,
onTap: () => _openPaymentDialog(context, 'savings', strings.depositSavings),
),
_ServiceCard(
icon: Icons.pie_chart_outline,
label: strings.buyShares,
onTap: () => _openPaymentDialog(context, 'shares', strings.buyShares),
),
_ServiceCard(
icon: Icons.how_to_reg_outlined,
label: strings.payRegistration,
onTap: () => _openPaymentDialog(context, 'registration', strings.payRegistration),
),
_ServiceCard(
icon: Icons.payments_outlined,
label: strings.repayLoan,
onTap: () => _openPaymentDialog(context, 'loan_repay', strings.repayLoan),
),
],
),
],
),
),
);
}
}

class _ServiceCard extends StatelessWidget {
final IconData icon;
final String label;
final VoidCallback onTap;
const _ServiceCard({required this.icon, required this.label, required this.onTap});
@override
Widget build(BuildContext context) {
return InkWell(
onTap: onTap,
borderRadius: BorderRadius.circular(16),
child: Card(
child: Padding(
padding: const EdgeInsets.all(12),
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
Icon(icon, color: AppTheme.gold, size: 30),
const SizedBox(height: 8),
Text(
label,
textAlign: TextAlign.center,
style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
),
],
),
),
),
);
}
}



