import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../services/export_service.dart';
import '../services/sacco_provider.dart';
import '../theme/app_theme.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  void _showAddExpenseDialog(BuildContext context) {
    final provider = context.read<SaccoProvider>();
    final isAm = provider.isAmharic;
    final reasonCtrl = TextEditingController();
    final amountCtrl = TextEditingController();
    final spentByCtrl = TextEditingController(text: provider.currentUser?.fullName ?? 'Admin');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardNavy,
        title: Text(
          isAm ? 'አዲስ ወጪ መዝግብ' : 'Record New Expense',
          style: const TextStyle(color: AppTheme.gold, fontSize: 17),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: reasonCtrl,
              decoration: InputDecoration(labelText: isAm ? 'የወጪው ምክንያት' : 'Expense Reason'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: amountCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: isAm ? 'መጠን (ብር)' : 'Amount (ETB)'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: spentByCtrl,
              decoration: InputDecoration(labelText: isAm ? 'ወጪውን ያደረገው' : 'Spent By'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isAm ? 'ዝጋ' : 'Close', style: const TextStyle(color: AppTheme.textMuted)),
          ),
          ElevatedButton(
            onPressed: () {
              final amt = double.tryParse(amountCtrl.text.trim()) ?? 0;
              if (amt <= 0 || reasonCtrl.text.trim().isEmpty) return;
              provider.addExpense(reasonCtrl.text.trim(), amt, spentByCtrl.text.trim());
              Navigator.pop(ctx);
            },
            child: Text(isAm ? 'መዝግብ' : 'Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaccoProvider>();
    final strings = AppStrings(provider.isAmharic);
    final isAm = provider.isAmharic;
    final fmt = NumberFormat('#,##0.00', 'en_US');

    final pendingMembers = provider.members.where((m) => !m.isApproved).toList();
    final pendingPayments = provider.paymentRequests.where((p) => !p.isApproved).toList();
    final pendingLoans = provider.loanRequests.where((l) => !l.isApproved).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.navAdmin),
        actions: [
          IconButton(
            tooltip: isAm ? 'Excel ሪፖርት አውርድ' : 'Export Excel Report',
            icon: const Icon(Icons.table_view_rounded, color: AppTheme.gold),
            onPressed: () async {
              final path = await ExportService.exportSaccoReportExcel(
                members: provider.members,
                expenses: provider.expenses,
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isAm ? 'የ Excel ሪፖርት ተቀምጧል: $path' : 'Excel saved: $path',
                    ),
                    backgroundColor: AppTheme.success,
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Overall SACCO Stats Grid
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.7,
            children: [
              _StatCard(
                isAm ? 'ጠቅላላ አባላት' : 'Total Members',
                '${provider.members.length}',
                AppTheme.gold,
              ),
              _StatCard(
                isAm ? 'ጠቅላላ ቁጠባ' : 'Total Savings',
                '${fmt.format(provider.totalSaccoSavings)} ETB',
                AppTheme.success,
              ),
              _StatCard(
                isAm ? 'ጠቅላላ ሼር ዋጋ' : 'Total Shares',
                '${fmt.format(provider.totalSaccoSharesValue)} ETB',
                AppTheme.gold,
              ),
              _StatCard(
                isAm ? 'ንቁ ብድሮች' : 'Active Loans',
                '${fmt.format(provider.totalActiveLoans)} ETB',
                AppTheme.danger,
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Export Excel & Add Expense Buttons
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final path = await ExportService.exportSaccoReportExcel(
                      members: provider.members,
                      expenses: provider.expenses,
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(isAm ? 'Excel ተዘጋጅቷል: $path' : 'Excel exported: $path'),
                          backgroundColor: AppTheme.success,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.download_rounded, size: 18),
                  label: Text(isAm ? 'Excel ሪፖርት' : 'Export Excel', style: const TextStyle(fontSize: 13)),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.gold,
                    side: const BorderSide(color: AppTheme.gold),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  onPressed: () => _showAddExpenseDialog(context),
                  icon: const Icon(Icons.add_circle_outline, size: 18),
                  label: Text(isAm ? 'ወጪ መዝግብ' : 'Add Expense', style: const TextStyle(fontSize: 13)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // 1. Pending Members
          Text(
            '${isAm ? 'ማጽደቅ የሚጠብቁ አዲስ አባላት' : 'Pending Member Approvals'} (${pendingMembers.length})',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.gold),
          ),
          const SizedBox(height: 8),
          if (pendingMembers.isEmpty)
            Text(isAm ? 'ምንም የለም' : 'None pending', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12))
          else
            ...pendingMembers.map(
              (m) => Card(
                child: ListTile(
                  title: Text('${m.fullName} (${m.id})'),
                  subtitle: Text('+251${m.phone} | FAN: ${m.faydaFan}'),
                  trailing: ElevatedButton(
                    onPressed: () => provider.approveMember(m.id),
                    child: Text(isAm ? 'አጽድቅ' : 'Approve'),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 18),

          // 2. Pending Payments
          Text(
            '${isAm ? 'ማጽደቅ የሚጠብቁ ክፍያዎች' : 'Pending Payment Approvals'} (${pendingPayments.length})',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.gold),
          ),
          const SizedBox(height: 8),
          if (pendingPayments.isEmpty)
            Text(isAm ? 'ምንም የለም' : 'None pending', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12))
          else
            ...pendingPayments.map(
              (p) => Card(
                child: ListTile(
                  title: Text('${p.memberName} (${p.type.toUpperCase()})'),
                  subtitle: Text('${fmt.format(p.amount)} ETB | Ref: ${p.receiptNo}'),
                  trailing: ElevatedButton(
                    onPressed: () => provider.approvePayment(p.id),
                    child: Text(isAm ? 'አጽድቅ' : 'Approve'),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 18),

          // 3. Pending Loans
          Text(
            '${isAm ? 'ማጽደቅ የሚጠብቁ ብድሮች' : 'Pending Loan Approvals'} (${pendingLoans.length})',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.gold),
          ),
          const SizedBox(height: 8),
          if (pendingLoans.isEmpty)
            Text(isAm ? 'ምንም የለም' : 'None pending', style: const TextStyle(color: AppTheme.textMuted, fontSize: 12))
          else
            ...pendingLoans.map(
              (l) => Card(
                child: ListTile(
                  title: Text('${l.memberName} - ${fmt.format(l.amount)} ETB'),
                  subtitle: Text('${l.loanType} | ${l.months} ${isAm ? 'ወራት' : 'mos'}'),
                  trailing: ElevatedButton(
                    onPressed: () => provider.approveLoan(l.id),
                    child: Text(isAm ? 'አጽድቅ' : 'Approve'),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 18),

          // 4. Policy Documents Upload
          Text(
            isAm ? 'የማኅበሩ ደንቦች መጫኛ' : 'Upload Policy Documents',
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.gold),
          ),
          const SizedBox(height: 8),
          ...provider.policyDocs.map(
            (doc) => Card(
              child: ListTile(
                title: Text(isAm ? doc.titleAm : doc.titleEn, style: const TextStyle(fontSize: 13)),
                subtitle: Text(doc.fileName ?? (isAm ? 'ፋይል አልተመረጠም' : 'No file selected'), style: const TextStyle(fontSize: 11)),
                trailing: IconButton(
                  icon: const Icon(Icons.upload_file, color: AppTheme.gold),
                  onPressed: () async {
                    final result = await FilePicker.platform.pickFiles();
                    if (result != null && result.files.single.path != null) {
                      provider.updatePolicyDoc(
                        doc.key,
                        result.files.single.path!,
                        result.files.single.name,
                      );
                    }
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatCard(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(color: AppTheme.textMuted, fontSize: 11)),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }
}
