import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../services/sacco_provider.dart';
import '../theme/app_theme.dart';

class AboutSaccoScreen extends StatelessWidget {
  const AboutSaccoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaccoProvider>();
    final strings = AppStrings(provider.isAmharic);
    final isAm = provider.isAmharic;

    return Scaffold(
      appBar: AppBar(title: Text(strings.navAbout)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  const Icon(Icons.anchor_rounded, size: 48, color: AppTheme.gold),
                  const SizedBox(height: 10),
                  Text(
                    strings.fullSaccoName,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.gold),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    strings.motto,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontStyle: FontStyle.italic, color: AppTheme.textMuted, fontSize: 13),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          _InfoBlock(
            title: isAm ? 'ራዕይ (Vision)' : 'Our Vision',
            body: isAm
                ? 'በኢትዮጵያ ውስጥ ቀዳሚ፣ ታማኝ እና ዘመናዊ የዲጂታል ገንዘብ ቁጠባና ብድር ኅብረት ሥራ ማኅበር ሆኖ የአባላትን ኢኮኖሚያዊ ብልጽግና ማረጋገጥ።'
                : 'To be a leading, trusted, and modern digital SACCO in Ethiopia, securing the economic prosperity of our members.',
          ),
          _InfoBlock(
            title: isAm ? 'ተልዕኮ (Mission)' : 'Our Mission',
            body: isAm
                ? 'የቁጠባ ባህልን በማዳበር፣ ፍትሐዊ እና ፈጣን የብድር አገልግሎት በመስጠት የአባላትን ኑሮ ማሻሻል።'
                : 'To foster a strong saving culture and provide fair, accessible credit services to uplift members' livelihoods.',
          ),
          _InfoBlock(
            title: isAm ? 'የቁጠባና ብድር ዋና መርሆዎች' : 'Core Savings & Credit Rules',
            body: isAm
                ? '• 1 ሼር (ዕጣ) ዋጋ = 1,000 ብር
• መደበኛ ቁጠባ ዓመታዊ ወለድ = 5%
• የብድር አቅም = ከተቆጠበው ገንዘብ እስከ 3 እጥፍ (3x)
• ዓመታዊ የብድር ወለድ = 12%'
                : '• 1 Share Price = 1,000 ETB
• Regular Savings Annual Interest = 5%
• Loan Capacity = Up to 3x of Regular Savings
• Annual Loan Interest Rate = 12%',
          ),
          const SizedBox(height: 12),
          Text(
            isAm ? 'የማኅበሩ መተዳደሪያ ደንብ እና መመሪያዎች' : 'Bylaws & Policy Documents',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...provider.policyDocs.map(
            (doc) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: const Icon(Icons.description_outlined, color: AppTheme.gold),
                title: Text(isAm ? doc.titleAm : doc.titleEn, style: const TextStyle(fontSize: 14)),
                subtitle: Text(
                  doc.fileName ?? (isAm ? 'ገና አልተጫነም' : 'Not uploaded yet'),
                  style: const TextStyle(fontSize: 12, color: AppTheme.textMuted),
                ),
                trailing: Icon(
                  doc.filePath != null ? Icons.check_circle : Icons.info_outline,
                  color: doc.filePath != null ? AppTheme.success : AppTheme.textMuted,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoBlock extends StatelessWidget {
  final String title;
  final String body;

  const _InfoBlock({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppTheme.gold)),
            const SizedBox(height: 8),
            Text(body, style: const TextStyle(fontSize: 13, height: 1.5, color: AppTheme.textWhite)),
          ],
        ),
      ),
    );
  }
}
