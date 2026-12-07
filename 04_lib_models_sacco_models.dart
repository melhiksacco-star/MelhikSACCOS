import 'package:flutter/foundation.dart';

enum TransactionType { deposit, withdrawal, loanDisbursement, loanRepayment, interest }

enum LoanStatus { pending, approved, active, rejected, completed }

class Beneficiary {
  final String fullName;
  final String relationship;
  final String phone;
  final double sharePercentage;

  Beneficiary({
    required this.fullName,
    required this.relationship,
    required this.phone,
    this.sharePercentage = 100.0,
  });

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'relationship': relationship,
      'phone': phone,
      'sharePercentage': sharePercentage,
    };
  }

  factory Beneficiary.fromMap(Map<String, dynamic> map) {
    return Beneficiary(
      fullName: map['fullName'] ?? '',
      relationship: map['relationship'] ?? '',
      phone: map['phone'] ?? '',
      sharePercentage: (map['sharePercentage'] ?? 100.0).toDouble(),
    );
  }
}

class Member {
  final String id;
  final String fullName;
  final String gender;
  final int age;
  final String phone;
  final String address;
  final String occupation;
  final DateTime registrationDate;
  double savingsBalance;
  double shareCapital;
  bool isActive;
  final Beneficiary? beneficiary;

  Member({
    required this.id,
    required this.fullName,
    required this.gender,
    required this.age,
    required this.phone,
    required this.address,
    this.occupation = '',
    required this.registrationDate,
    this.savingsBalance = 0.0,
    this.shareCapital = 0.0,
    this.isActive = true,
    this.beneficiary,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'fullName': fullName,
      'gender': gender,
      'age': age,
      'phone': phone,
      'address': address,
      'occupation': occupation,
      'registrationDate': registrationDate.toIso8601String(),
      'savingsBalance': savingsBalance,
      'shareCapital': shareCapital,
      'isActive': isActive,
      'beneficiary': beneficiary?.toMap(),
    };
  }

  factory Member.fromMap(Map<String, dynamic> map) {
    return Member(
      id: map['id'] ?? '',
      fullName: map['fullName'] ?? '',
      gender: map['gender'] ?? 'Male',
      age: map['age'] ?? 18,
      phone: map['phone'] ?? '',
      address: map['address'] ?? '',
      occupation: map['occupation'] ?? '',
      registrationDate: DateTime.tryParse(map['registrationDate'] ?? '') ?? DateTime.now(),
      savingsBalance: (map['savingsBalance'] ?? 0.0).toDouble(),
      shareCapital: (map['shareCapital'] ?? 0.0).toDouble(),
      isActive: map['isActive'] ?? true,
      beneficiary: map['beneficiary'] != null ? Beneficiary.fromMap(map['beneficiary']) : null,
    );
  }
}

class SaccoTransaction {
  final String id;
  final String memberId;
  final String memberName;
  final TransactionType type;
  final double amount;
  final DateTime date;
  final String description;

  SaccoTransaction({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.type,
    required this.amount,
    required this.date,
    this.description = '',
  });
}

class Loan {
  final String id;
  final String memberId;
  final String memberName;
  final double principalAmount;
  final double interestRate;
  final int durationMonths;
  final DateTime requestDate;
  DateTime? approvalDate;
  double remainingBalance;
  LoanStatus status;
  final String purpose;

  Loan({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.principalAmount,
    required this.interestRate,
    required this.durationMonths,
    required this.requestDate,
    this.approvalDate,
    required this.remainingBalance,
    this.status = LoanStatus.pending,
    this.purpose = '',
  });

  double get totalRepayable => principalAmount + (principalAmount * (interestRate / 100) * (durationMonths / 12));
  double get monthlyInstallment => totalRepayable / durationMonths;
}
