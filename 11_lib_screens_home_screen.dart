import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../services/sacco_provider.dart';
import '../theme/app_theme.dart';
import 'login_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _openPaymentDialog(BuildContext context, String type, String title) {
    final provider = context.read<SaccoProvider>();
    final strings = AppStrings(provider.isAmharic);
    final isAm = provider.isAmharic;

    final amountCtrl = TextEditingController();
    final receiptCtrl = TextEditingController();
    String? receiptPath;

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
                TextField(
                  controller: amountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: type == 'shares'
                        ? (isAm ? 'የሼር ብዛት (1 ሼር = 1,000 ብር)' : 'Number of Shares (1 = 1,000 ETB)')
                        : (isAm ? 'የገንዘብ መጠን (ብር)' : 'Amount (ETB)'),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: receiptCtrl,
                  decoration: InputDecoration(
                    labelText: isAm ? 'የደረሰኝ / Ref ቁጥር' : 'Receipt / Transaction No.',
                  ),
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final img = await ImagePicker().pickImage(source: ImageSource.gallery);
                    if (img != null) {
                      setDialogState(() => receiptPath = img.path);
                    }
                  },
                  icon: const Icon(Icons.upload_file, color: AppTheme.gold),
                  label: Text(
                    receiptPath == null
                        ? (isAm ? 'የደረሰኝ ፎቶ አያይዝ' : 'Attach Receipt Image')
                        : (isAm ? 'ፎቶ ተያይዟል ✓' : 'Image Attached ✓'),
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
                final rawVal = double.tryParse(amountCtrl.text.trim()) ?? 0;
                if (rawVal <= 0 || receiptCtrl.text.trim().isEmpty) return;

                final finalAmount = type == 'shares' ? rawVal * 1000.0 : rawVal;
                provider.submitPaymentRequest(
                  type: type,
                  amount: finalAmount,
                  receiptNo: receiptCtrl.text.trim(),
                  receiptImagePath: receiptPath,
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
    final provider = context.watch<SaccoProvider>();
    final strings = AppStrings(provider.isAmharic);
    final user = provider.currentUser;
    final fmt = NumberFormat('#,##0.00', 'en_US');

    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.appBrand, style: const TextStyle(color: AppTheme.gold, fontWeight: FontWeight.bold)),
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
                MaterialPageRoute(builder: (_) => const LoginScreen()),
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
                    provider.isAmharic
                        ? 'ዓመታዊ 5% ወለድ ግምት: ${fmt.format(user.savingsInterest5Percent)} ብር'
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
