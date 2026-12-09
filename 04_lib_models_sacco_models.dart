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

    notifyListeners();
  }

  void _seedInitialData() {
    members = [
      MemberModel(
        id: 'MS-0001',
        firstName: 'አስተዳዳሪ',
        fatherName: 'መልሕቅ',
        grandFatherName: 'ዋና',
        fullNameAm: 'አስተዳዳሪ መልሕቅ ዋና',
        fullNameEn: 'Admin Melhik Wana',
        faydaFan: '1000200030004001',
        phone: '911000000',
        dob: '01/Jan/1988',
        dobEth: '22/04/1980',
        dobGreg: '01/01/1988',
        age: 38,
        gender: 'ወንድ',
        genderAm: 'ወንድ',
        genderEn: 'Male',
        address: 'አዲስ አበባ፣ ቦሌ፣ ወረዳ 03',
        cityAm: 'አዲስ አበባ',
        cityEn: 'Addis Ababa',
        subCityAm: 'ቦሌ',
        subCityEn: 'Bole',
        woredaAm: 'ወረዳ 03',
        woredaEn: 'Woreda 03',
        occupation: 'የግል ድርጅት ሰራተኛ',
        pin: '0000',
        isAdmin: true,
        isApproved: true,
        benFirstName: 'ሰላም',
        benFatherName: 'ታደሰ',
        benGrandFatherName: 'በላይ',
        benFullNameAm: 'ሰላም ታደሰ በላይ',
        benFullNameEn: 'Selam Tadesse Belay',
        benFaydaFan: '1000200030004002',
        benDobEth: '10/06/1984',
        benDobGreg: '18/02/1992',
        benGenderAm: 'ሴት',
        benGenderEn: 'Female',
        benPhone: '911223344',
        benRelationship: 'የትዳር አጋር',
        savings: 50000.0,
        sharesCount: 20,
        dividend: 2500.0,
      ),
      MemberModel(
        id: 'MS-0002',
        firstName: 'አበበ',
        fatherName: 'ከበደ',
        grandFatherName: 'ወልዴ',
        fullNameAm: 'አበበ ከበደ ወልዴ',
        fullNameEn: 'Abebe Kebede Wolde',
        faydaFan: '2000300040005001',
        phone: '911123456',
        dob: '15/May/1992',
        dobEth: '07/09/1984',
        dobGreg: '15/05/1992',
        age: 34,
        gender: 'ወንድ',
        genderAm: 'ወንድ',
        genderEn: 'Male',
        address: 'አዲስ አበባ፣ የካ፣ ወረዳ 08',
        cityAm: 'አዲስ አበባ',
        cityEn: 'Addis Ababa',
        subCityAm: 'የካ',
        subCityEn: 'Yeka',
        woredaAm: 'ወረዳ 08',
        woredaEn: 'Woreda 08',
        occupation: 'የመንግስት ሰራተኛ',
        pin: '1234',
        isAdmin: false,
        isApproved: true,
        benFirstName: 'ትዕግስት',
        benFatherName: 'ከበደ',
        benGrandFatherName: 'ወልዴ',
        benFullNameAm: 'ትዕግስት ከበደ ወልዴ',
        benFullNameEn: 'Tigist Kebede Wolde',
        benFaydaFan: '2000300040005002',
        benDobEth: '12/03/1987',
        benDobGreg: '21/11/1994',
        benGenderAm: 'ሴት',
        benGenderEn: 'Female',
        benPhone: '912345678',
        benRelationship: 'እናት',
        savings: 25000.0,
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
      if (req.type == 'savings') {
        member.savings += req.amount;
      } else if (req.type == 'shares') {
        member.sharesCount += (req.amount ~/ 1000);
      } else if (req.type == 'loan_repay') {
        member.loanPaid += req.amount;
      } else if (req.type == 'registration' || req.type == 'service_fee') {
        member.isApproved = true;
      }
      if (currentUser?.id == member.id) {
        currentUser = member;
      }
    }
    _saveToStorage();
    notifyListeners();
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
      totalReturn: calc['totalReturn']!,purpose: purpose,
guarantorId: guarantorId,
date: DateFormat('dd/MMM/yyyy').format(DateTime.now()),
isApproved: false,
);
loanRequests.insert(0, req);
_saveToStorage();
notifyListeners();
}
void approveLoan(String loanId) {
final lIdx = loanRequests.indexWhere((l) => l.id == loanId);
if (lIdx == -1 || loanRequests[lIdx].isApproved) return;
final req = loanRequests[lIdx];
req.isApproved = true;
final mIdx = members.indexWhere((m) => m.id == req.memberId);
if (mIdx != -1) {
members[mIdx].loanTaken += req.totalReturn;
if (currentUser?.id == members[mIdx].id) {
currentUser = members[mIdx];
}
}
_saveToStorage();
notifyListeners();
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
expenses.insert(
0,
ExpenseModel(
id: 'EXP-${DateTime.now().millisecondsSinceEpoch}',
reason: reason,
amount: amount,
spentBy: spentBy,
date: DateFormat('dd/MMM/yyyy').format(DateTime.now()),
),
);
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
double get totalSaccoSavings => members.fold(0.0, (sum, m) => sum + m.savings);
double get totalSaccoSharesValue => members.fold(0.0, (sum, m) => sum + m.shareValue);
double get totalActiveLoans => members.fold(0.0, (sum, m) => sum + m.remainingLoan);
double get totalExpensesAmount => expenses.fold(0.0, (sum, e) => sum + e.amount);
}
