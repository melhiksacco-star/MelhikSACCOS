class MemberModel {
  String id;
  String firstName;
  String fatherName;
  String grandFatherName;
  String faydaFan;
  String phone;
  String dob;
  int age;
  String gender;
  String nationality;
  String address;
  String occupation;
  String pin;
  bool isAdmin;
  bool isApproved;
  String? photoPath;

  String benFirstName;
  String benFatherName;
  String benGrandFatherName;
  String benFaydaFan;
  String benDob;
  int benAge;
  String benGender;
  String benPhone;
  String benRelationship;

  double regularSavings;
  double voluntarySavings;
  int sharesCount;
  double loanTaken;
  double loanPaid;
  double dividend;

  MemberModel({
    required this.id,
    required this.firstName,
    required this.fatherName,
    required this.grandFatherName,
    required this.faydaFan,
    required this.phone,
    required this.dob,
    required this.age,
    required this.gender,
    this.nationality = 'ኢትዮጵያዊ (Ethiopian)',
    required this.address,
    required this.occupation,
    required this.pin,
    this.isAdmin = false,
    this.isApproved = true,
    this.photoPath,
    required this.benFirstName,
    required this.benFatherName,
    required this.benGrandFatherName,
    required this.benFaydaFan,
    this.benDob = '01/Jan/1995',
    this.benAge = 30,
    this.benGender = 'ሴት',
    required this.benPhone,
    required this.benRelationship,
    double savings = 0.0,
    double? regularSavings,
    this.voluntarySavings = 0.0,
    this.sharesCount = 0,
    this.loanTaken = 0.0,
    this.loanPaid = 0.0,
    this.dividend = 0.0,
  }) : regularSavings = regularSavings ?? savings;

  double get savings => regularSavings + voluntarySavings;

  set savings(double val) {
    regularSavings = val - voluntarySavings;
    if (regularSavings < 0) {
      regularSavings = val;
      voluntarySavings = 0;
    }
  }

  String get fullName => '$firstName $fatherName $grandFatherName'.trim();
  String get benFullName => '$benFirstName $benFatherName $benGrandFatherName'.trim();
  double get shareValue => sharesCount * 1000.0;
  double get savingsInterest5Percent => savings * 0.05;
  double get loanCapacity3x => savings * 3.0;
  double get remainingLoan => (loanTaken - loanPaid) < 0 ? 0.0 : (loanTaken - loanPaid);

  Map<String, dynamic> toJson() => {
        'id': id,
        'firstName': firstName,
        'fatherName': fatherName,
        'grandFatherName': grandFatherName,
        'faydaFan': faydaFan,
        'phone': phone,
        'dob': dob,
        'age': age,
        'gender': gender,
        'nationality': nationality,
        'address': address,
        'occupation': occupation,
        'pin': pin,
        'isAdmin': isAdmin,
        'isApproved': isApproved,
        'photoPath': photoPath,
        'benFirstName': benFirstName,
        'benFatherName': benFatherName,
        'benGrandFatherName': benGrandFatherName,
        'benFaydaFan': benFaydaFan,
        'benDob': benDob,
        'benAge': benAge,
        'benGender': benGender,
        'benPhone': benPhone,
        'benRelationship': benRelationship,
        'savings': savings,
        'regularSavings': regularSavings,
        'voluntarySavings': voluntarySavings,
        'sharesCount': sharesCount,
        'loanTaken': loanTaken,
        'loanPaid': loanPaid,
        'dividend': dividend,
      };

  factory MemberModel.fromJson(Map<String, dynamic> j) {
    final double totalSav = (j['savings'] ?? 0).toDouble();
    final double regSav = j.containsKey('regularSavings')
        ? (j['regularSavings'] ?? 0).toDouble()
        : totalSav;
    final double volSav = (j['voluntarySavings'] ?? 0).toDouble();

    return MemberModel(
      id: j['id'] ?? '',
      firstName: j['firstName'] ?? '',
      fatherName: j['fatherName'] ?? '',
      grandFatherName: j['grandFatherName'] ?? '',
      faydaFan: j['faydaFan'] ?? '',
      phone: j['phone'] ?? '',
      dob: j['dob'] ?? '',
      age: j['age'] ?? 25,
      gender: j['gender'] ?? 'ወንድ',
      nationality: j['nationality'] ?? 'ኢትዮጵያዊ (Ethiopian)',
      address: j['address'] ?? '',
      occupation: j['occupation'] ?? '',
      pin: j['pin'] ?? '1234',
      isAdmin: j['isAdmin'] ?? false,
      isApproved: j['isApproved'] ?? true,
      photoPath: j['photoPath'],
      benFirstName: j['benFirstName'] ?? '',
      benFatherName: j['benFatherName'] ?? '',
      benGrandFatherName: j['benGrandFatherName'] ?? '',
      benFaydaFan: j['benFaydaFan'] ?? '',
      benDob: j['benDob'] ?? '',
      benAge: j['benAge'] ?? 25,
      benGender: j['benGender'] ?? 'ሴት',
      benPhone: j['benPhone'] ?? '',
      benRelationship: j['benRelationship'] ?? 'እህት',
      regularSavings: regSav,
      voluntarySavings: volSav,
      sharesCount: j['sharesCount'] ?? 0,
      loanTaken: (j['loanTaken'] ?? 0).toDouble(),
      loanPaid: (j['loanPaid'] ?? 0).toDouble(),
      dividend: (j['dividend'] ?? 0).toDouble(),
    );
  }
}

class PaymentRequestModel {
  String id;
  String memberId;
  String memberName;
  String type;
  double amount;
  String receiptNo;
  String date;
  String? receiptImagePath;
  bool isApproved;
  String? rejectionReason;

  PaymentRequestModel({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.type,
    required this.amount,
    required this.receiptNo,
    required this.date,
    this.receiptImagePath,
    this.isApproved = false,
    this.rejectionReason,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'memberId': memberId,
        'memberName': memberName,
        'type': type,
        'amount': amount,
        'receiptNo': receiptNo,
        'date': date,
        'receiptImagePath': receiptImagePath,
        'isApproved': isApproved,
        'rejectionReason': rejectionReason,
      };

  factory PaymentRequestModel.fromJson(Map<String, dynamic> j) => PaymentRequestModel(
        id: j['id'] ?? '',
        memberId: j['memberId'] ?? '',
        memberName: j['memberName'] ?? '',
        type: j['type'] ?? '',
        amount: (j['amount'] ?? 0).toDouble(),
        receiptNo: j['receiptNo'] ?? '',
        date: j['date'] ?? '',
        receiptImagePath: j['receiptImagePath'],
        isApproved: j['isApproved'] ?? false,
        rejectionReason: j['rejectionReason'],
      );
}

class LoanRequestModel {
  String id;
  String memberId;
  String memberName;
  String loanType;
  double amount;
  int months;
  double monthlyPayment;
  double totalInterest;
  double totalReturn;
  String purpose;
  String guarantorId;
  bool guarantorAccepted;
  String date;
  bool isApproved;
  String? rejectionReason;

  LoanRequestModel({
    required this.id,
    required this.memberId,
    required this.memberName,
    required this.loanType,
    required this.amount,
    required this.months,
    required this.monthlyPayment,
    required this.totalInterest,
    required this.totalReturn,
    required this.purpose,
    required this.guarantorId,
    this.guarantorAccepted = false,
    required this.date,
    this.isApproved = false,
    this.rejectionReason,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'memberId': memberId,
        'memberName': memberName,
        'loanType': loanType,
        'amount': amount,
        'months': months,
        'monthlyPayment': monthlyPayment,
        'totalInterest': totalInterest,
        'totalReturn': totalReturn,
        'purpose': purpose,
        'guarantorId': guarantorId,
        'guarantorAccepted': guarantorAccepted,
        'date': date,
        'isApproved': isApproved,
        'rejectionReason': rejectionReason,
      };

  factory LoanRequestModel.fromJson(Map<String, dynamic> j) => LoanRequestModel(
        id: j['id'] ?? '',
        memberId: j['memberId'] ?? '',
        memberName: j['memberName'] ?? '',
        loanType: j['loanType'] ?? '',
        amount: (j['amount'] ?? 0).toDouble(),
        months: j['months'] ?? 12,
        monthlyPayment: (j['monthlyPayment'] ?? 0).toDouble(),
        totalInterest: (j['totalInterest'] ?? 0).toDouble(),
        totalReturn: (j['totalReturn'] ?? 0).toDouble(),
        purpose: j['purpose'] ?? '',
        guarantorId: j['guarantorId'] ?? '',
        guarantorAccepted: j['guarantorAccepted'] ?? false,
        date: j['date'] ?? '',
        isApproved: j['isApproved'] ?? false,
        rejectionReason: j['rejectionReason'],
      );
}

class ExpenseModel {
  String id;
  String reason;
  double amount;
  String spentBy;
  String date;

  ExpenseModel({
    required this.id,
    required this.reason,
    required this.amount,
    required this.spentBy,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'reason': reason,
        'amount': amount,
        'spentBy': spentBy,
        'date': date,
      };

  factory ExpenseModel.fromJson(Map<String, dynamic> j) => ExpenseModel(
        id: j['id'] ?? '',
        reason: j['reason'] ?? '',
        amount: (j['amount'] ?? 0).toDouble(),
        spentBy: j['spentBy'] ?? '',
        date: j['date'] ?? '',
      );
}

class PolicyDocModel {
  String key;
  String titleAm;
  String titleEn;
  String? filePath;
  String? fileName;

  PolicyDocModel({
    required this.key,
    required this.titleAm,
    required this.titleEn,
    this.filePath,
    this.fileName,
  });

  Map<String, dynamic> toJson() => {
        'key': key,
        'titleAm': titleAm,
        'titleEn': titleEn,
        'filePath': filePath,
        'fileName': fileName,
      };

  factory PolicyDocModel.fromJson(Map<String, dynamic> j) => PolicyDocModel(
        key: j['key'] ?? '',
        titleAm: j['titleAm'] ?? '',
        titleEn: j['titleEn'] ?? '',
        filePath: j['filePath'],
        fileName: j['fileName'],
      );
}

class LedgerTransactionModel {
  String id;
  String memberId;
  String memberName;
  String category; // 'regular_savings', 'voluntary_savings', 'share', 'loan_disbursement', 'loan_repayment', 'expense', 'dividend'
  String description;
double amount;
bool isCredit;
String referenceNo;
String date;
LedgerTransactionModel({
required this.id,
required this.memberId,
required this.memberName,
required this.category,
required this.description,
required this.amount,
required this.isCredit,
required this.referenceNo,
required this.date,
});
Map<String, dynamic> toJson() => {
'id': id,
'memberId': memberId,
'memberName': memberName,
'category': category,
'description': description,
'amount': amount,
'isCredit': isCredit,
'referenceNo': referenceNo,
'date': date,
};
factory LedgerTransactionModel.fromJson(Map<String, dynamic> j) => LedgerTransactionModel(
id: j['id'] ?? '',
memberId: j['memberId'] ?? '',
memberName: j['memberName'] ?? '',
category: j['category'] ?? '',
description: j['description'] ?? '',
amount: (j['amount'] ?? 0).toDouble(),
isCredit: j['isCredit'] ?? true,
referenceNo: j['referenceNo'] ?? '',
date: j['date'] ?? '',
);
}
