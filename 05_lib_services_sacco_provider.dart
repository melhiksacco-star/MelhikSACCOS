import 'package:flutter/material.dart';
import 'sacco_models.dart';

class SaccoProvider extends ChangeNotifier {
  final List<Member> _members = [];
  final List<SaccoTransaction> _transactions = [];
  final List<Loan> _loans = [];
  Member? _currentMember;

  List<Member> get members => List.unmodifiable(_members);
  List<SaccoTransaction> get transactions => List.unmodifiable(_transactions);
  List<Loan> get loans => List.unmodifiable(_loans);
  Member? get currentMember => _currentMember;

  double get totalSavings => _members.fold(0.0, (sum, m) => sum + m.savingsBalance);
  double get totalShareCapital => _members.fold(0.0, (sum, m) => sum + m.shareCapital);
  double get totalActiveLoans => _loans
      .where((l) => l.status == LoanStatus.active || l.status == LoanStatus.approved)
      .fold(0.0, (sum, l) => sum + l.remainingBalance);

  void setCurrentMember(Member? member) {
    _currentMember = member;
    notifyListeners();
  }

  void registerMember(Member member) {
    _members.add(member);
    if (member.savingsBalance > 0) {
      _transactions.insert(
        0,
        SaccoTransaction(
          id: 'TXN-${DateTime.now().millisecondsSinceEpoch}',
          memberId: member.id,
          memberName: member.fullName,
          type: TransactionType.deposit,
          amount: member.savingsBalance,
          date: DateTime.now(),
          description: 'Initial Registration Deposit',
        ),
      );
    }
    _currentMember ??= member;
    notifyListeners();
  }

  void addDeposit(String memberId, double amount, {String description = 'Regular Savings Deposit'}) {
    if (amount <= 0) return;
    final index = _members.indexWhere((m) => m.id == memberId);
    if (index == -1) return;

    _members[index].savingsBalance += amount;
    _transactions.insert(
      0,
      SaccoTransaction(
        id: 'TXN-${DateTime.now().millisecondsSinceEpoch}',
        memberId: memberId,
        memberName: _members[index].fullName,
        type: TransactionType.deposit,
        amount: amount,
        date: DateTime.now(),
        description: description,
      ),
    );
    notifyListeners();
  }

  bool withdrawSavings(String memberId, double amount, {String description = 'Savings Withdrawal'}) {
    if (amount <= 0) return false;
    final index = _members.indexWhere((m) => m.id == memberId);
    if (index == -1 || _members[index].savingsBalance < amount) return false;

    _members[index].savingsBalance -= amount;
    _transactions.insert(
      0,
      SaccoTransaction(
        id: 'TXN-${DateTime.now().millisecondsSinceEpoch}',
        memberId: memberId,
        memberName: _members[index].fullName,
        type: TransactionType.withdrawal,
        amount: amount,
        date: DateTime.now(),
        description: description,
      ),
    );
    notifyListeners();
    return true;
  }

  void requestLoan(Loan loan) {
    _loans.insert(0, loan);
    notifyListeners();
  }

  void approveLoan(String loanId) {
    final index = _loans.indexWhere((l) => l.id == loanId);
    if (index == -1) return;

    _loans[index].status = LoanStatus.active;
    _loans[index].approvalDate = DateTime.now();
    _loans[index].remainingBalance = _loans[index].totalRepayable;

    _transactions.insert(
      0,
      SaccoTransaction(
        id: 'TXN-${DateTime.now().millisecondsSinceEpoch}',
        memberId: _loans[index].memberId,
        memberName: _loans[index].memberName,
        type: TransactionType.loanDisbursement,
        amount: _loans[index].principalAmount,
        date: DateTime.now(),
        description: 'Loan Disbursement (${_loans[index].id})',
      ),
    );
    notifyListeners();
  }

  void repayLoan(String loanId, double amount) {
    if (amount <= 0) return;
    final index = _loans.indexWhere((l) => l.id == loanId);
    if (index == -1) return;

    _loans[index].remainingBalance -= amount;
    if (_loans[index].remainingBalance <= 0) {
      _loans[index].remainingBalance = 0;
      _loans[index].status = LoanStatus.completed;
    }

    _transactions.insert(
      0,
      SaccoTransaction(
        id: 'TXN-${DateTime.now().millisecondsSinceEpoch}',
        memberId: _loans[index].memberId,
        memberName: _loans[index].memberName,
        type: TransactionType.loanRepayment,
        amount: amount,
        date: DateTime.now(),
        description: 'Loan Repayment (${_loans[index].id})',
      ),
    );
    notifyListeners();
  }
}
