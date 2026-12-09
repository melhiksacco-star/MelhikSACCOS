class MemberModel {
  String id;
  String firstName;
  String fatherName;
  String grandFatherName;
  String fullNameAm;
  String fullNameEn;
  String faydaFan;
  String phone;
  String dob;
  String dobEth;
  String dobGreg;
  int age;
  String gender;
  String genderAm;
  String genderEn;
  String nationality;
  String address;
  String cityAm;
  String cityEn;
  String subCityAm;
  String subCityEn;
  String woredaAm;
  String woredaEn;
  String occupation;
  String pin;
  bool isAdmin;
  bool isApproved;
  String? photoPath;

  String benFirstName;
  String benFatherName;
  String benGrandFatherName;
  String benFullNameAm;
  String benFullNameEn;
  String benFaydaFan;
  String benDob;
  String benDobEth;
  String benDobGreg;
  int benAge;
  String benGender;
  String benGenderAm;
  String benGenderEn;
  String benPhone;
  String benCityAm;
  String benCityEn;
  String benSubCityAm;
  String benSubCityEn;
  String benWoredaAm;
  String benWoredaEn;
  String benRelationship;

  double savings;
  int sharesCount;
  double loanTaken;
  double loanPaid;
  double dividend;

  MemberModel({
    required this.id,
    required this.firstName,
    required this.fatherName,
    required this.grandFatherName,
    this.fullNameAm = '',
    this.fullNameEn = '',
    required this.faydaFan,
    required this.phone,
    required this.dob,
    this.dobEth = '',
    this.dobGreg = '',
    required this.age,
    required this.gender,
    this.genderAm = '',
    this.genderEn = '',
    this.nationality = 'ኢትዮጵያዊ (Ethiopian)',
    required this.address,
    this.cityAm = '',
    this.cityEn = '',
    this.subCityAm = '',
    this.subCityEn = '',
    this.woredaAm = '',
    this.woredaEn = '',
    required this.occupation,
    required this.pin,
    this.isAdmin = false,
    this.isApproved = true,
    this.photoPath,
    required this.benFirstName,
    required this.benFatherName,
    required this.benGrandFatherName,
    this.benFullNameAm = '',
    this.benFullNameEn = '',
    required this.benFaydaFan,
    this.benDob = '01/Jan/1995',
    this.benDobEth = '',
    this.benDobGreg = '',
    this.benAge = 30,
    this.benGender = 'ሴት',
    this.benGenderAm = '',
    this.benGenderEn = '',
    required this.benPhone,
    this.benCityAm = '',
    this.benCityEn = '',
    this.benSubCityAm = '',
    this.benSubCityEn = '',
    this.benWoredaAm = '',
    this.benWoredaEn = '',
    required this.benRelationship,
    this.savings = 0.0,
    this.sharesCount = 0,
    this.loanTaken = 0.0,
    this.loanPaid = 0.0,
    this.dividend = 0.0,
  });

  String get fullName {
    if (fullNameAm.isNotEmpty || fullNameEn.isNotEmpty) {
      return [fullNameAm, fullNameEn].where((e) => e.isNotEmpty).join(' / ');
    }
    return '$firstName $fatherName $grandFatherName'.trim();
  }

  String get benFullName {
    if (benFullNameAm.isNotEmpty || benFullNameEn.isNotEmpty) {
      return [benFullNameAm, benFullNameEn].where((e) => e.isNotEmpty).join(' / ');
    }
    return '$benFirstName $benFatherName $benGrandFatherName'.trim();
  }

  double get shareValue => sharesCount * 1000.0;
  double get savingsInterest5Percent => savings * 0.05;
  double get loanCapacity3x => savings * 3.0;
  double get remainingLoan => (loanTaken - loanPaid) < 0 ? 0.0 : (loanTaken - loanPaid);

  Map<String, dynamic> toJson() => {
        'id': id,
        'firstName': firstName,
        'fatherName': fatherName,
        'grandFatherName': grandFatherName,
        'fullNameAm': fullNameAm,
        'fullNameEn': fullNameEn,
        'faydaFan': faydaFan,
        'phone': phone,
        'dob': dob,
        'dobEth': dobEth,
        'dobGreg': dobGreg,
        'age': age,
        'gender': gender,
        'genderAm': genderAm,
        'genderEn': genderEn,
        'nationality': nationality,
        'address': address,
        'cityAm': cityAm,
        'cityEn': cityEn,
        'subCityAm': subCityAm,
        'subCityEn': subCityEn,
        'woredaAm': woredaAm,
        'woredaEn': woredaEn,
        'occupation': occupation,
        'pin': pin,
        'isAdmin': isAdmin,
        'isApproved': isApproved,
        'photoPath': photoPath,
        'benFirstName': benFirstName,
        'benFatherName': benFatherName,
        'benGrandFatherName': benGrandFatherName,
        'benFullNameAm': benFullNameAm,
        'benFullNameEn': benFullNameEn,
        'benFaydaFan': benFaydaFan,
        'benDob': benDob,
        'benDobEth': benDobEth,
        'benDobGreg': benDobGreg,
        'benAge': benAge,
        'benGender': benGender,
        'benGenderAm': benGenderAm,
        'benGenderEn': benGenderEn,
        'benPhone': benPhone,
        'benCityAm': benCityAm,
        'benCityEn': benCityEn,
        'benSubCityAm': benSubCityAm,
        'benSubCityEn': benSubCityEn,
        'benWoredaAm': benWoredaAm,
        'benWoredaEn': benWoredaEn,
        'benRelationship': benRelationship,
        'savings': savings,
        'sharesCount': sharesCount,
        'loanTaken': loanTaken,
        'loanPaid': loanPaid,
        'dividend': dividend,
      };

  factory MemberModel.fromJson(Map<String, dynamic> j) => MemberModel(
        id: j['id'] ?? '',
        firstName: j['firstName'] ?? '',
        fatherName: j['fatherName'] ?? '',
        grandFatherName: j['grandFatherName'] ?? '',
        fullNameAm: j['fullNameAm'] ?? '',
        fullNameEn: j['fullNameEn'] ?? '',
        faydaFan: j['faydaFan'] ?? '',
        phone: j['phone'] ?? '',
        dob: j['dob'] ?? '',
        dobEth: j['dobEth'] ?? '',
        dobGreg: j['dobGreg'] ?? '',
        age: j['age'] ?? 25,
        gender: j['gender'] ?? 'ወንድ',
        genderAm: j['genderAm'] ?? '',
        genderEn: j['genderEn'] ?? '',
        nationality: j['nationality'] ?? 'ኢትዮጵያዊ (Ethiopian)',
        address: j['address'] ?? '',
        cityAm: j['cityAm'] ?? '',
        cityEn: j['cityEn'] ?? '',
        subCityAm: j['subCityAm'] ?? '',
        subCityEn: j['subCityEn'] ?? '',
        woredaAm: j['woredaAm'] ?? '',
        woredaEn: j['woredaEn'] ?? '',
        occupation: j['occupation'] ?? '',
        pin: j['pin'] ?? '1234',
        isAdmin: j['isAdmin'] ?? false,
        isApproved: j['isApproved'] ?? true,
        photoPath: j['photoPath'],
        benFirstName: j['benFirstName'] ?? '',
        benFatherName: j['benFatherName'] ?? '',
        benGrandFatherName: j['benGrandFatherName'] ?? '',
        benFullNameAm: j['benFullNameAm'] ?? '',
        benFullNameEn: j['benFullNameEn'] ?? '',
        benFaydaFan: j['benFaydaFan'] ?? '',
        benDob: j['benDob'] ?? '',
        benDobEth: j['benDobEth'] ?? '',
        benDobGreg: j['benDobGreg'] ?? '',
        benAge: j['benAge'] ?? 25,
        benGender: j['benGender'] ?? 'ሴት',
        benGenderAm: j['benGenderAm'] ?? '',
        benGenderEn: j['benGenderEn'] ?? '',
        benPhone: j['benPhone'] ?? '',
        benCityAm: j['benCityAm'] ?? '',
        benCityEn: j['benCityEn'] ?? '',
        benSubCityAm: j['benSubCityAm'] ?? '',
        benSubCityEn: j['benSubCityEn'] ?? '',
        benWoredaAm: j['benWoredaAm'] ?? '',
        benWoredaEn: j['benWoredaEn'] ?? '',
        benRelationship: j['benRelationship'] ?? 'እህት',
        savings: (j['savings'] ?? 0).toDouble(),
        sharesCount: j['sharesCount'] ?? 0,
        loanTaken: (j['loanTaken'] ?? 0).toDouble(),
        loanPaid: (j['loanPaid'] ?? 0).toDouble(),
        dividend: (j['dividend'] ?? 0).toDouble(),
      );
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
  String date;
  bool isApproved;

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
    required this.date,
    this.isApproved = false,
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
        'date': date,
        'isApproved': isApproved,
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
date: j['date'] ?? '',
isApproved: j['isApproved'] ?? false,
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
