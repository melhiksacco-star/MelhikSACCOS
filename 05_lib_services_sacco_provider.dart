import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/sacco_models.dart';

class SaccoProvider extends ChangeNotifier {
  bool isAmharic = true;
  MemberModel? currentUser;

  List<MemberModel> members = [];
  List<PaymentRequestModel> paymentRequests = [];
  List<LoanRequestModel> loanRequests = [];
  List<ExpenseModel> expenses = [];
  List<PolicyDocModel> policyDocs = [];
  List<LedgerTransactionModel> ledgerTransactions = [];

  SaccoProvider() {
    _initData();
  }

  void toggleLanguage() {
    isAmharic = !isAmharic;
    _saveToStorage();
    notifyListeners();
  }

  Future<void> _initData() async {
    final prefs = await SharedPreferences.getInstance();
    isAmharic = prefs.getBool('isAmharic') ?? true;

    final membersJson = prefs.getString('members');
    if (membersJson != null) {
      final List decoded = jsonDecode(membersJson);
      members = decoded.map((e) => MemberModel.fromJson(e)).toList();
    } else {
      _seedInitialData();
    }

    final paymentsJson = prefs.getString('paymentRequests');
    if (paymentsJson != null) {
      final List decoded = jsonDecode(paymentsJson);
      paymentRequests = decoded.map((e) => PaymentRequestModel.fromJson(e)).toList();
    }

    final loansJson = prefs.getString('loanRequests');
    if (loansJson != null) {
      final List decoded = jsonDecode(loansJson);
      loanRequests = decoded.map((e) => LoanRequestModel.fromJson(e)).toList();
    }

    final expensesJson = prefs.getString('expenses');
    if (expensesJson != null) {
      final List decoded = jsonDecode(expensesJson);
      expenses = decoded.map((e) => ExpenseModel.fromJson(e)).toList();
    }

    final docsJson = prefs.getString('policyDocs');
    if (docsJson != null) {
      final List decoded = jsonDecode(docsJson);
      policyDocs = decoded.map((e) => PolicyDocModel.fromJson(e)).toList();
    } else {
      _seedPolicyDocs();
    }

    final ledgerJson = prefs.getString('ledgerTransactions');
    if (ledgerJson != null) {
      final List decoded = jsonDecode(ledgerJson);
      ledgerTransactions = decoded.map((e) => LedgerTransactionModel.fromJson(e)).toList();
    }

    notifyListeners();
  }

  void _seedInitialData() {
    members = [
      MemberModel(
        id: 'MS-0001',
        firstName: 'አስተዳዳሪ',
        fatherName: 'መልሕቅ',
        grandFatherName: 'ዋና',
        faydaFan: '1000200030004001',
        phone: '911000000',
        dob: '01/Jan/1988',
        age: 38,
        gender: 'ወንድ',
        address: 'አዲስ አበባ፣ ቦሌ',
        occupation: 'የግል ድርጅት ሠራተኛ',
        pin: '0000',
        isAdmin: true,
        isApproved: true,
        benFirstName: 'ሰላም',
        benFatherName: 'ታደሰ',
        benGrandFatherName: 'በላይ',
        benFaydaFan: '1000200030004002',
        benPhone: '911223344',
        benRelationship: 'የትዳር አጋር',
        regularSavings: 40000.0,
        voluntarySavings: 10000.0,
        sharesCount: 20,
        dividend: 2500.0,
      ),
      MemberModel(
        id: 'MS-0002',
        firstName: 'አበበ',
        fatherName: 'ከበደ',
        grandFatherName: 'ወልዴ',
        faydaFan: '2000300040005001',
        phone: '911123456',
        dob: '15/May/1992',
        age: 34,
        gender: 'ወንድ',
        address: 'አዲስ አበባ፣ የካ',
        occupation: 'የመንግሥት ሠራተኛ',
        pin: '1234',
        isAdmin: false,
        isApproved: true,
        benFirstName: 'ትዕግስት',
        benFatherName: 'ከበደ',
        benGrandFatherName: 'ወልዴ',
        benFaydaFan: '2000300040005002',
        benPhone: '912345678',
        benRelationship: 'እናት',
        regularSavings: 20000.0,
        voluntarySavings: 5000.0,
        sharesCount: 10,
        loanTaken: 30000.0,
        loanPaid: 10000.0,
        dividend: 1200.0,
      ),
    ];
    _saveToStorage();
  }

  void _seedPolicyDocs() {
    policyDocs = [
      PolicyDocModel(
        key: 'bylaw',
        titleAm: 'የማኅበሩ መተዳደሪያ ደንብ (Bylaw)',
        titleEn: 'Cooperative Bylaw',
      ),
      PolicyDocModel(
        key: 'saving_policy',
        titleAm: 'የቁጠባ አሰራር መመሪያ',
        titleEn: 'Savings Policy & Guidelines',
      ),
      PolicyDocModel(
        key: 'loan_policy',
        titleAm: 'የብድር አሰጣጥ እና አመላለስ መመሪያ',
        titleEn: 'Loan & Credit Policy',
      ),
      PolicyDocModel(
        key: 'dividend_policy',
        titleAm: 'የትርፍ ክፍፍል (Dividend) መመሪያ',
        titleEn: 'Dividend Distribution Policy',
      ),
      PolicyDocModel(
        key: 'hr_admin_policy',
        titleAm: 'የሰው ኃይል እና አስተዳደር መመሪያ',
        titleEn: 'HR & Administration Policy',
      ),
      PolicyDocModel(
        key: 'finance_audit_policy',
        titleAm: 'የፋይናንስ እና ኦዲት መመሪያ',
        titleEn: 'Finance & Audit Policy',
      ),
    ];
    _saveToStorage();
  }

  Future<void> _saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isAmharic', isAmharic);
    await prefs.setString('members', jsonEncode(members.map((e) => e.toJson()).toList()));
    await prefs.setString('paymentRequests', jsonEncode(paymentRequests.map((e) => e.toJson()).toList()));
    await prefs.setString('loanRequests', jsonEncode(loanRequests.map((e) => e.toJson()).toList()));
    await prefs.setString('expenses', jsonEncode(expenses.map((e) => e.toJson()).toList()));
    await prefs.setString('policyDocs', jsonEncode(policyDocs.map((e) => e.toJson()).toList()));
    await prefs.setString('ledgerTransactions', jsonEncode(ledgerTransactions.map((e) => e.toJson()).toList()));
  }

  void _recordLedger({
    required String memberId,
    required String memberName,
    required String category,
    required String description,
    required double amount,
    required bool isCredit,
    required String referenceNo,
    String? customDate,
  }) {
    ledgerTransactions.insert(
      0,
      LedgerTransactionModel(
        id: 'TXN-${DateTime.now().millisecondsSinceEpoch}',
        memberId: memberId,
        memberName: memberName,
        category: category,
        description: description,
        amount: amount,
        isCredit: isCredit,
        referenceNo: referenceNo,
        date: customDate ?? DateFormat('dd/MMM/yyyy').format(DateTime.now()),
      ),
    );
  }

  String? login(String phone, String pin) {
    final cleanPhone = phone.trim();
    final idx = members.indexWhere((m) => m.phone == cleanPhone && m.pin == pin.trim());
    if (idx == -1) {
      return isAmharic
          ? 'የተሳሳተ ስልክ ቁጥር ወይም ፒን (PIN) አስገብተዋል!'
          : 'Invalid phone number or PIN!';
    }
    if (!members[idx].isApproved) {
      return isAmharic
          ? 'አባልነትዎ ገና በአስተዳዳሪ አልጸደቀም። እባክዎ ትንሽ ይጠብቁ።'
          : 'Your membership is pending admin approval.';
    }
    currentUser = members[idx];
    notifyListeners();
    return null;
  }

  void logout() {
    currentUser = null;
    notifyListeners();
  }

  String generateNextMemberId() {
    final nextNum = members.length + 1;
    return 'MS-${nextNum.toString().padLeft(4, '0')}';
  }

  String? checkDuplicateMember(String phone, String faydaFan) {
    if (members.any((m) => m.phone == phone.trim())) {
      return isAmharic
          ? 'ይህ ስልክ ቁጥር ቀደም ብሎ ተመዝግቧል!'
          : 'This phone number is already registered!';
    }
    if (faydaFan.trim().isNotEmpty && members.any((m) => m.faydaFan == faydaFan.trim())) {
      return isAmharic
          ? 'ይህ የፋይዳ ቁጥር (FAN) ቀደም ብሎ ተመዝግቧል!'
          : 'This Fayda FAN is already registered!';
    }
    return null;
  }

  void registerMember(MemberModel newMember, {List<PaymentRequestModel> initialPayments = const []}) {
    members.add(newMember);
    for (final p in initialPayments) {
      paymentRequests.insert(0, p);
    }
    _saveToStorage();
    notifyListeners();
  }

  void submitPaymentRequest({
    required String type,
    required double amount,
    required String receiptNo,
    String? receiptImagePath,
    String? customDate,
  }) {
    if (currentUser == null) return;
    final req = PaymentRequestModel(
      id: 'PAY-${DateTime.now().millisecondsSinceEpoch}',
      memberId: currentUser!.id,
      memberName: currentUser!.fullName,
      type: type,
      amount: amount,
      receiptNo: receiptNo,
      date: customDate ?? DateFormat('dd/MMM/yyyy').format(DateTime.now()),
      receiptImagePath: receiptImagePath,
      isApproved: false,
    );
    paymentRequests.insert(0, req);
    _saveToStorage();
    notifyListeners();
  }

  void approvePayment(String paymentId) {
    final pIdx = paymentRequests.indexWhere((p) => p.id == paymentId);
    if (pIdx == -1 || paymentRequests[pIdx].isApproved) return;

    final req = paymentRequests[pIdx];
    req.isApproved = true;

    final mIdx = members.indexWhere((m) => m.id == req.memberId);
    if (mIdx != -1) {
      final member = members[mIdx];
      String desc = req.type;

      if (req.type == 'savings' || req.type == 'regular_savings') {
        member.regularSavings += req.amount;
        desc = 'መደበኛ ቁጠባ (Regular Savings)';
      } else if (req.type == 'voluntary_savings') {
        member.voluntarySavings += req.amount;
        desc = 'የፍላጎት ቁጠባ (Voluntary Savings)';
      } else if (req.type == 'shares') {
        member.sharesCount += (req.amount ~/ 1000);
        desc = 'የአክሲዮን ግዢ (Share Purchase)';
      } else if (req.type == 'loan_repay') {
        member.loanPaid += req.amount;
        desc = 'የብድር ተመላሽ (Loan Repayment)';
      } else if (req.type == 'registration' || req.type == 'service_fee') {
        member.isApproved = true;
        desc = 'የምዝገባ / አገልግሎት ክፍያ';
      }

      _recordLedger(
        memberId: member.id,
        memberName: member.fullName,
        category: req.type,
        description: desc,
        amount: req.amount,
        isCredit: true,
        referenceNo: req.receiptNo,
        customDate: req.date,
      );

      if (currentUser?.id == member.id) {
        currentUser = member;
}
}
_saveToStorage();
notifyListeners();
}
void rejectPayment(String paymentId, String reason) {
final pIdx = paymentRequests.indexWhere((p) => p.id == paymentId);
if (pIdx != -1) {
paymentRequests[pIdx].rejectionReason = reason;
_saveToStorage();
notifyListeners();
}
}
Map<String, double> calculateLoan(double amount, int months, {double annualRate = 0.12}) {
final totalInterest = amount * annualRate * (months / 12.0);
final totalReturn = amount + totalInterest;
final monthlyPayment = totalReturn / months;
return {
'monthlyPayment': monthlyPayment,
'totalInterest': totalInterest,
'totalReturn': totalReturn,
};
}
void submitLoanRequest({
required String loanType,
required double amount,
required int months,
required String purpose,
required String guarantorId,
}) {
if (currentUser == null) return;
final calc = calculateLoan(amount, months);
final req = LoanRequestModel(
id: 'LN-${DateTime.now().millisecondsSinceEpoch}',
memberId: currentUser!.id,
memberName: currentUser!.fullName,
loanType: loanType,
amount: amount,
months: months,
monthlyPayment: calc['monthlyPayment']!,
totalInterest: calc['totalInterest']!,
totalReturn: calc['totalReturn']!,
purpose: purpose,
guarantorId: guarantorId,
guarantorAccepted: guarantorId.isEmpty,
date: DateFormat('dd/MMM/yyyy').format(DateTime.now()),
isApproved: false,
);
loanRequests.insert(0, req);
_saveToStorage();
notifyListeners();
}
void acceptGuarantee(String loanId) {
final lIdx = loanRequests.indexWhere((l) => l.id == loanId);
if (lIdx != -1) {
loanRequests[lIdx].guarantorAccepted = true;
_saveToStorage();
notifyListeners();
}
}
void approveMember(String memberId) {
final idx = members.indexWhere((m) => m.id == memberId);
if (idx != -1) {
members[idx].isApproved = true;
_saveToStorage();
notifyListeners();
}
}
void addExpense(String reason, double amount, String spentBy) {
final dateStr = DateFormat('dd/MMM/yyyy').format(DateTime.now());
final expId = 'EXP-${DateTime.now().millisecondsSinceEpoch}';
expenses.insert(
0,
ExpenseModel(
id: expId,
reason: reason,
amount: amount,
spentBy: spentBy,
date: dateStr,
),
);
_recordLedger(
memberId: 'ADMIN',
memberName: spentBy,
category: 'expense',
description: 'የሥራ ማስኬጃ ወጪ: $reason',
amount: amount,
isCredit: false,
referenceNo: expId,
customDate: dateStr,
);
_saveToStorage();
notifyListeners();
}
void distributeAnnualDividendsAndInterest({
required double savingsInterestRate,
required double shareDividendRate,
}) {
final dateStr = DateFormat('dd/MMM/yyyy').format(DateTime.now());
for (final m in members) {
if (!m.isApproved) continue;
final interestEarned = m.savings * savingsInterestRate;
final divEarned = m.shareValue * shareDividendRate;
m.regularSavings += interestEarned;
m.dividend += divEarned;
if (interestEarned > 0) {
_recordLedger(
memberId: m.id,
memberName: m.fullName,
category: 'regular_savings',
description: 'ዓመታዊ የቁጠባ ወለድ (${(savingsInterestRate * 100).toStringAsFixed(1)}%)',
amount: interestEarned,
isCredit: true,
referenceNo: 'INT-${DateTime.now().year}',
customDate: dateStr,
);
}
if (divEarned > 0) {
_recordLedger(
memberId: m.id,
memberName: m.fullName,
category: 'dividend',
description: 'ዓመታዊ የአክሲዮን ትርፍ ክፍፍል (${(shareDividendRate * 100).toStringAsFixed(1)}%)',
amount: divEarned,
isCredit: true,
referenceNo: 'DIV-${DateTime.now().year}',
customDate: dateStr,
);
}
}
if (currentUser != null) {
final idx = members.indexWhere((m) => m.id == currentUser!.id);
if (idx != -1) currentUser = members[idx];
}
_saveToStorage();
notifyListeners();
}
void updatePolicyDoc(String key, String filePath, String fileName) {
final idx = policyDocs.indexWhere((d) => d.key == key);
if (idx != -1) {
policyDocs[idx].filePath = filePath;
policyDocs[idx].fileName = fileName;
_saveToStorage();
notifyListeners();
}
}
double get totalRegularSavings => members.fold(0.0, (sum, m) => sum + m.regularSavings);
double get totalVoluntarySavings => members.fold(0.0, (sum, m) => sum + m.voluntarySavings);
double get totalSaccoSavings => members.fold(0.0, (sum, m) => sum + m.savings);
double get totalSaccoSharesValue => members.fold(0.0, (sum, m) => sum + m.shareValue);
double get totalActiveLoans => members.fold(0.0, (sum, m) => sum + m.remainingLoan);
double get totalExpensesAmount => expenses.fold(0.0, (sum, e) => sum + e.amount);
}









  




  
