import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import '../l10n/app_strings.dart';
import '../models/sacco_models.dart';
import '../services/sacco_provider.dart';
import '../theme/app_theme.dart';

class RegistrationScreen extends StatefulWidget {
  const RegistrationScreen({super.key});

  @override
  State<RegistrationScreen> createState() => _RegistrationScreenState();
}

class _RegistrationScreenState extends State<RegistrationScreen> {
  int _currentStep = 0;
  final ImagePicker _picker = ImagePicker();

  final _faydaCtrl = TextEditingController();
  final _firstNameCtrl = TextEditingController();
  final _fatherNameCtrl = TextEditingController();
  final _grandFatherCtrl = TextEditingController();
  final _dobCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  bool _lockMemberFayda = false;
  bool _lockMemberName = false;
  bool _lockMemberDob = false;

  String _gender = 'ወንድ';
  String _occupation = 'የመንግሥት ሠራተኛ';
  String? _faydaFrontPath;
  String? _faydaBackPath;
  String? _passportPhotoPath;

  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  bool _otpSent = false;
  bool _otpVerified = false;

  final _benFaydaCtrl = TextEditingController();
  final _benFirstCtrl = TextEditingController();
  final _benFatherCtrl = TextEditingController();
  final _benGrandFatherCtrl = TextEditingController();
  final _benPhoneCtrl = TextEditingController();

  bool _lockBenFayda = false;
  bool _lockBenName = false;
  String? _benFaydaFrontPath;
  String? _benFaydaBackPath;
  final String _benGender = 'ሴት';
  String _benRelation = 'የትዳር አጋር';

  final _regFeeCtrl = TextEditingController(text: '500');
  final _shareFeeCtrl = TextEditingController(text: '1000');
  final _savingFeeCtrl = TextEditingController(text: '1000');
  final _serviceFeeCtrl = TextEditingController(text: '200');
  final _receiptNoCtrl = TextEditingController();
  final _paymentEthDateCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  final _confirmPinCtrl = TextEditingController();
  String? _receiptImgPath;

  final List<String> _occupationOptions = [
    'የመንግሥት ሠራተኛ',
    'የግል ድርጅት ሠራተኛ',
    'የግል',
  ];

  final List<String> _relationshipOptions = [
    'ልጅ',
    'የትዳር አጋር',
    'ወንድም',
    'እናት',
    'ሌላ',
  ];

  @override
  void initState() {
    super.initState();
    _paymentEthDateCtrl.text = _toEthiopianDateString(DateTime.now());
    _regFeeCtrl.addListener(_recalculateTotal);
    _shareFeeCtrl.addListener(_recalculateTotal);
    _savingFeeCtrl.addListener(_recalculateTotal);
    _serviceFeeCtrl.addListener(_recalculateTotal);
  }

  void _recalculateTotal() {
    if (mounted) setState(() {});
  }

  double get _totalRegistrationDeposit {
    final reg = double.tryParse(_regFeeCtrl.text.trim()) ?? 0;
    final share = double.tryParse(_shareFeeCtrl.text.trim()) ?? 0;
    final saving = double.tryParse(_savingFeeCtrl.text.trim()) ?? 0;
    final service = double.tryParse(_serviceFeeCtrl.text.trim()) ?? 0;
    return reg + share + saving + service;
  }

  @override
  void dispose() {
    _faydaCtrl.dispose();
    _firstNameCtrl.dispose();
    _fatherNameCtrl.dispose();
    _grandFatherCtrl.dispose();
    _dobCtrl.dispose();
    _ageCtrl.dispose();
    _addressCtrl.dispose();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    _benFaydaCtrl.dispose();
    _benFirstCtrl.dispose();
    _benFatherCtrl.dispose();
    _benGrandFatherCtrl.dispose();
    _benPhoneCtrl.dispose();
    _regFeeCtrl.dispose();
    _shareFeeCtrl.dispose();
    _savingFeeCtrl.dispose();
    _serviceFeeCtrl.dispose();
    _receiptNoCtrl.dispose();
    _paymentEthDateCtrl.dispose();
    _pinCtrl.dispose();
    _confirmPinCtrl.dispose();
    super.dispose();
  }

  String _toEthiopianDateString(DateTime greg) {
    final jdn = _gregorianToJdn(greg.year, greg.month, greg.day);
    const jdEpochOffset = 1723856;
    final r = (jdn - jdEpochOffset) % 1461;
    final n = (r % 365) + 365 * (r ~/ 1460);
    final ethYear = 4 * ((jdn - jdEpochOffset) ~/ 1461) + (r ~/ 365) - (r ~/ 1460);
    final ethMonth = (n ~/ 30) + 1;
    final ethDay = (n % 30) + 1;
    return '${ethDay.toString().padLeft(2, '0')}/${ethMonth.toString().padLeft(2, '0')}/$ethYear ዓ.ም';
  }

  int _gregorianToJdn(int y, int m, int d) {
    final a = (14 - m) ~/ 12;
    final y2 = y + 4800 - a;
    final m2 = m + 12 * a - 3;
    return d + ((153 * m2 + 2) ~/ 5) + 365 * y2 + (y2 ~/ 4) - (y2 ~/ 100) + (y2 ~/ 400) - 32045;
  }

  Future<String?> _cropPortraitFromFayda(String sourcePath) async {
    try {
      final bytes = await File(sourcePath).readAsBytes();
      final decoded = img.decodeImage(bytes);
      if (decoded == null) return sourcePath;

      final cropX = (decoded.width * 0.04).round();
      final cropY = (decoded.height * 0.22).round();
      final cropW = (decoded.width * 0.30).round();
      final cropH = (decoded.height * 0.62).round();

      final cropped = img.copyCrop(
        decoded,
        x: cropX.clamp(0, decoded.width - 1),
        y: cropY.clamp(0, decoded.height - 1),
        width: cropW.clamp(1, decoded.width - cropX),
        height: cropH.clamp(1, decoded.height - cropY),
      );

      final dir = await getApplicationDocumentsDirectory();
      final outPath = '${dir.path}/fayda_portrait_${DateTime.now().millisecondsSinceEpoch}.jpg';
      await File(outPath).writeAsBytes(img.encodeJpg(cropped, quality: 90));
      return outPath;
    } catch (_) {
      return sourcePath;
    }
  }

  Future<Map<String, String>> _extractFaydaDetails(String imagePath) async {
    final result = <String, String>{};
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final recognized = await recognizer.processImage(inputImage);
      await recognizer.close();

      final rawText = recognized.text;
      final digitsOnly = rawText.replaceAll(RegExp(r'[^0-9]'), '');
      final fanMatch = RegExp(r'\d{16}').firstMatch(digitsOnly);
      if (fanMatch != null) {
        result['fan'] = fanMatch.group(0)!;
      }

      final dobMatch = RegExp(
        r'(\d{4}[\/\-]\d{2}[\/\-]\d{2}|\d{2}[\/\-]\d{2}[\/\-]\d{4}|\d{1,2}\s+[A-Za-z]{3,9}\s+\d{4})',
      ).firstMatch(rawText);
      if (dobMatch != null) {
        result['dob'] = dobMatch.group(0)!;
        final yearMatch = RegExp(r'(19|20)\d{2}').firstMatch(result['dob']!);
        if (yearMatch != null) {
          final birthYear = int.tryParse(yearMatch.group(0)!);
          if (birthYear != null) {
            final calcAge = DateTime.now().year - birthYear;
            if (calcAge > 0 && calcAge < 120) {
              result['age'] = calcAge.toString();
            }
          }
        }
      }

      final lines = rawText.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
      for (final line in lines) {
        final upper = line.toUpperCase();
        if (upper.contains('ETHIOPIA') ||
            upper.contains('FAYDA') ||
            upper.contains('DIGITAL') ||
            upper.contains('NATIONAL') ||
            upper.contains('DATE') ||
            upper.contains('SEX') ||
            upper.contains('FAN')) {
          continue;
        }
        final words = line.split(RegExp(r'\s+')).where((w) => RegExp(r'^[A-Za-z]{2,}$').hasMatch(w)).toList();
        if (words.length >= 3) {
          result['firstName'] = words[0];
          result['fatherName'] = words[1];
          result['grandFatherName'] = words[2];
          break;
        }
      }
    } catch (_) {}
    return result;
  }

  Future<void> _scanMemberFayda(bool isFront) async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    setState(() {
      if (isFront) {
        _faydaFrontPath = picked.path;
      } else {
        _faydaBackPath = picked.path;
      }
    });

    if (isFront) {
      final croppedPath = await _cropPortraitFromFayda(picked.path);
      if (croppedPath != null && mounted) {
        setState(() => _passportPhotoPath = croppedPath);
      }
    }

    final parsed = await _extractFaydaDetails(picked.path);
    if (!mounted) return;

    setState(() {
      if (parsed['fan'] != null) {
        _faydaCtrl.text = parsed['fan']!;
        _lockMemberFayda = true;
      }
      if (parsed['firstName'] != null) {
        _firstNameCtrl.text = parsed['firstName']!;
        _fatherNameCtrl.text = parsed['fatherName'] ?? '';
        _grandFatherCtrl.text = parsed['grandFatherName'] ?? '';
        _lockMemberName = true;
      }
      if (parsed['dob'] != null) {
        _dobCtrl.text = parsed['dob']!;
        _lockMemberDob = true;
      }
      if (parsed['age'] != null) {
        _ageCtrl.text = parsed['age']!;
      }
    });
  }

  Future<void> _scanBeneficiaryFayda(bool isFront) async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    setState(() {
      if (isFront) {
        _benFaydaFrontPath = picked.path;
      } else {
        _benFaydaBackPath = picked.path;
      }
    });

    final parsed = await _extractFaydaDetails(picked.path);
    if (!mounted) return;

    setState(() {
      if (parsed['fan'] != null) {
        _benFaydaCtrl.text = parsed['fan']!;
        _lockBenFayda = true;
      }
      if (parsed['firstName'] != null) {
        _benFirstCtrl.text = parsed['firstName']!;
        _benFatherCtrl.text = parsed['fatherName'] ?? '';
        _benGrandFatherCtrl.text = parsed['grandFatherName'] ?? '';
        _lockBenName = true;
      }
    });
  }

  Future<void> _scanReceiptScreenshot() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return;

    setState(() => _receiptImgPath = picked.path);

    try {
      final inputImage = InputImage.fromFilePath(picked.path);
      final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final recognized = await recognizer.processImage(inputImage);
      await recognizer.close();

      final text = recognized.text;

      final refMatch = RegExp(r'\b(FT[A-Z0-9]{8,14}|[A-Z]{2,3}[0-9]{8,14}|[0-9]{10,16})\b').firstMatch(text);
      if (refMatch != null) {
        _receiptNoCtrl.text = refMatch.group(0)!;
      }

      DateTime parsedGregDate = DateTime.now();
      final isoMatch = RegExp(r'(20\d{2})[\/\-](\d{1,2})[\/\-](\d{1,2})').firstMatch(text);
      final dmyMatch = RegExp(r'(\d{1,2})[\/\-](\d{1,2})[\/\-](20\d{2})').firstMatch(text);

      if (isoMatch != null) {
        final y = int.parse(isoMatch.group(1)!);
        final m = int.parse(isoMatch.group(2)!);
        final d = int.parse(isoMatch.group(3)!);
        parsedGregDate = DateTime(y, m, d);
      } else if (dmyMatch != null) {
        final d = int.parse(dmyMatch.group(1)!);
        final m = int.parse(dmyMatch.group(2)!);
        final y = int.parse(dmyMatch.group(3)!);
        parsedGregDate = DateTime(y, m, d);
      }

      setState(() {
        _paymentEthDateCtrl.text = _toEthiopianDateString(parsedGregDate);
      });
    } catch (_) {}
  }

  void _showMsg(String msg, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isError ? AppTheme.danger : AppTheme.success,
      ),
    );
  }

  void _onStepContinue(SaccoProvider provider) {
    final isAm = provider.isAmharic;

    if (_currentStep == 0) {
      if (_faydaCtrl.text.trim().length != 16) {
        _showMsg(isAm ? 'እባክዎ ባለ 16-አሃዝ የፋይዳ ቁጥር ያስገቡ' : 'Please enter a 16-digit Fayda FAN');
        return;
      }
      if (_firstNameCtrl.text.trim().isEmpty ||
          _fatherNameCtrl.text.trim().isEmpty ||
          _grandFatherCtrl.text.trim().isEmpty) {
        _showMsg(isAm ? 'እባክዎ ሙሉ ስምዎን እስከ አያት ያስገቡ' : 'Please enter your full name');
        return;
      }
      setState(() => _currentStep = 1);
    } else if (_currentStep == 1) {
      if (_phoneCtrl.text.trim().length != 9) {
        _showMsg(isAm ? 'ባለ 9 አሃዝ ስልክ ቁጥር ያስገቡ' : 'Enter a valid 9-digit phone number');
        return;
      }
      if (!_otpVerified) {
        _showMsg(isAm ? 'እባክዎ መጀመሪያ የ OTP ኮድ ያረጋግጡ' : 'Please verify your OTP code first');
        return;
      }
      setState(() => _currentStep = 2);
    } else if (_currentStep == 2) {
      if (_benFirstCtrl.text.trim().isEmpty ||
          _benFatherCtrl.text.trim().isEmpty ||
          _benPhoneCtrl.text.trim().length != 9) {
        _showMsg(isAm ? 'እባክዎ የወራሽ መረጃ እና ስልክ በትክክል ይሙሉ' : 'Fill valid beneficiary details');
        return;
      }
      setState(() => _currentStep = 3);
    } else if (_currentStep == 3) {
      if (_receiptNoCtrl.text.trim().isEmpty) {
        _showMsg(isAm ? 'እባክዎ የክፍያ ደረሰኝ ቁጥር ያስገቡ' : 'Enter payment receipt number');
        return;
      }
      if (_pinCtrl.text.length != 4 || _pinCtrl.text != _confirmPinCtrl.text) {
        _showMsg(isAm ? 'ባለ 4 አሃዝ ፒን (PIN) አልተመሳሰለም' : '4-digit PINs do not match');
        return;
      }
      _submitRegistration(provider);
    }
  }

  void _submitRegistration(SaccoProvider provider) {
    final newId = provider.generateNextMemberId();
    final ethDate = _paymentEthDateCtrl.text.trim();
    final receiptNo = _receiptNoCtrl.text.trim();

    final member = MemberModel(
      id: newId,
      firstName: _firstNameCtrl.text.trim(),
      fatherName: _fatherNameCtrl.text.trim(),
      grandFatherName: _grandFatherCtrl.text.trim(),
      faydaFan: _faydaCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      dob: _dobCtrl.text.trim().isEmpty ? '01/Jan/1995' : _dobCtrl.text.trim(),
      age: int.tryParse(_ageCtrl.text.trim()) ?? 25,
      gender: _gender,
      address: _addressCtrl.text.trim().isEmpty ? 'አዲስ አበባ' : _addressCtrl.text.trim(),
      occupation: _occupation,
      pin: _pinCtrl.text.trim(),
      isAdmin: false,
      isApproved: false,
      photoPath: _passportPhotoPath,
      benFirstName: _benFirstCtrl.text.trim(),
      benFatherName: _benFatherCtrl.text.trim(),
      benGrandFatherName: _benGrandFatherCtrl.text.trim(),
      benFaydaFan: _benFaydaCtrl.text.trim().isEmpty ? '0000000000000000' : _benFaydaCtrl.text.trim(),
      benGender: _benGender,
      benPhone: _benPhoneCtrl.text.trim(),
      benRelationship: _benRelation,
    );

    final regAmt = double.tryParse(_regFeeCtrl.text.trim()) ?? 0;
    final shareAmt = double.tryParse(_shareFeeCtrl.text.trim()) ?? 0;
    final savingAmt = double.tryParse(_savingFeeCtrl.text.trim()) ?? 0;
    final serviceAmt = double.tryParse(_serviceFeeCtrl.text.trim()) ?? 0;

    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final initialPayments = <PaymentRequestModel>[];

    if (regAmt > 0) {
      initialPayments.add(PaymentRequestModel(
        id: 'PAY-${nowMs + 1}',
        memberId: newId,
        memberName: member.fullName,
        type: 'registration',
        amount: regAmt,
        receiptNo: receiptNo,
        date: ethDate,
        receiptImagePath: _receiptImgPath,
      ));
    }
    if (shareAmt > 0) {
      initialPayments.add(PaymentRequestModel(
        id: 'PAY-${nowMs + 2}',
        memberId: newId,
        memberName: member.fullName,
        type: 'shares',
        amount: shareAmt,
        receiptNo: receiptNo,
        date: ethDate,
        receiptImagePath: _receiptImgPath,
      ));
    }
    if (savingAmt > 0) {
      initialPayments.add(PaymentRequestModel(
        id: 'PAY-${nowMs + 3}',
        memberId: newId,
        memberName: member.fullName,
        type: 'savings',
        amount: savingAmt,
        receiptNo: receiptNo,
        date: ethDate,
        receiptImagePath: _receiptImgPath,
      ));
    }
    if (serviceAmt > 0) {
      initialPayments.add(PaymentRequestModel(
        id: 'PAY-${nowMs + 4}',
        memberId: newId,
        memberName: member.fullName,
        type: 'service_fee',
        amount: serviceAmt,
        receiptNo: receiptNo,
        date: ethDate,
        receiptImagePath: _receiptImgPath,
      ));
    }

    provider.registerMember(member, initialPayments: initialPayments);

    _showMsg(
      provider.isAmharic
          ? 'ምዝገባዎ ተልኳል! መለያ ቁጥርዎ፡ $newId (አስተዳዳሪ እስኪያጸድቀው ይጠብቁ)'
          : 'Registration submitted! ID: $newId (Awaiting admin approval)',
      isError: false,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SaccoProvider>();
    final strings = AppStrings(provider.isAmharic);
    final isAm = provider.isAmharic;
    final fmt = NumberFormat('#,##0.00', 'en_US');

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.newMemberReg),
        actions: [
          TextButton(
            onPressed: provider.toggleLanguage,
            child: Text(strings.shortLangLabel, style: const TextStyle(color: AppTheme.gold)),
          ),
        ],
      ),
      body: Stepper(
        type: StepperType.vertical,
        currentStep: _currentStep,
        onStepContinue: () => _onStepContinue(provider),
        onStepCancel: () {
          if (_currentStep > 0) {
            setState(() => _currentStep -= 1);
          } else {
            Navigator.of(context).pop();
          }
        },
        controlsBuilder: (context, details) {
          return Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Row(
              children: [
                ElevatedButton(
                  onPressed: details.onStepContinue,
                  child: Text(_currentStep == 3 ? strings.completeReg : strings.continueBtn),
                ),
                const SizedBox(width: 12),
                TextButton(
                  onPressed: details.onStepCancel,
                  child: Text(strings.cancelBtn, style: const TextStyle(color: AppTheme.textMuted)),
                ),
              ],
            ),
          );
        },
        steps: [
          Step(
            isActive: _currentStep >= 0,
            state: _currentStep > 0 ? StepState.complete : StepState.indexed,
            title: Text(strings.step1Title, style: const TextStyle(fontWeight: FontWeight.bold)),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _scanMemberFayda(true),
                        icon: Icon(
                          _faydaFrontPath != null ? Icons.check_circle : Icons.credit_card,
                          color: _faydaFrontPath != null ? AppTheme.success : AppTheme.gold,
                          size: 18,
                        ),
                        label: Text(strings.scanFaydaFront, style: const TextStyle(fontSize: 11)),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _scanMemberFayda(false),
                        icon: Icon(
                          _faydaBackPath != null ? Icons.check_circle : Icons.flip_to_back,
                          color: _faydaBackPath != null ? AppTheme.success : AppTheme.gold,
                          size: 18,
                        ),
                        label: Text(strings.scanFaydaBack, style: const TextStyle(fontSize: 11)),
                      ),
                    ),
                  ],
                ),
                if (_passportPhotoPath != null) ...[
                  const SizedBox(height: 12),
                  Center(
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.file(
                            File(_passportPhotoPath!),
                            width: 95,
                            height: 110,
                            fit: BoxFit.cover,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isAm ? 'ከፋይዳ የተቆረጠ የአባል ፎቶ ✓' : 'Cropped Fayda Photo ✓',
                          style: const TextStyle(color: AppTheme.success, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: _faydaCtrl,
                  readOnly: _lockMemberFayda,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(16),
                  ],
                  decoration: InputDecoration(
                    labelText: strings.faydaFan,
                    suffixIcon: Icon(
                      _lockMemberFayda ? Icons.lock : Icons.verified_user_outlined,
                      color: _lockMemberFayda ? AppTheme.gold : AppTheme.textMuted,
                      size: 18,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _firstNameCtrl,
                  readOnly: _lockMemberName,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\u1200-\u137F\s]')),
                  ],
                  decoration: InputDecoration(
                    labelText: strings.firstName,
                    suffixIcon: _lockMemberName ? const Icon(Icons.lock, size: 16, color: AppTheme.gold) : null,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _fatherNameCtrl,
                  readOnly: _lockMemberName,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\u1200-\u137F\s]')),
                  ],
                  decoration: InputDecoration(
                    labelText: strings.fatherName,
                    suffixIcon: _lockMemberName ? const Icon(Icons.lock, size: 16, color: AppTheme.gold) : null,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _grandFatherCtrl,
                  readOnly: _lockMemberName,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\u1200-\u137F\s]')),
                  ],
                  decoration: InputDecoration(
                    labelText: strings.grandFatherName,
                    suffixIcon: _lockMemberName ? const Icon(Icons.lock, size: 16, color: AppTheme.gold) : null,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _dobCtrl,
                        readOnly: _lockMemberDob,
                        decoration: InputDecoration(
                          labelText: strings.dob,
                          suffixIcon: _lockMemberDob ? const Icon(Icons.lock, size: 16, color: AppTheme.gold) : null,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 90,
                      child: TextField(
                        controller: _ageCtrl,
                        readOnly: _lockMemberDob,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(3),
                        ],
                        decoration: InputDecoration(labelText: strings.age),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _gender,
                  decoration: InputDecoration(labelText: strings.gender),
                  items: [
                    DropdownMenuItem(value: 'ወንድ', child: Text(strings.male)),
                    DropdownMenuItem(value: 'ሴት', child: Text(strings.female)),
                  ],
                  onChanged: (v) => setState(() => _gender = v ?? 'ወንድ'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _occupation,
                  decoration: InputDecoration(labelText: strings.occupation),
                  items: _occupationOptions
                      .map((occ) => DropdownMenuItem(value: occ, child: Text(occ)))
                      .toList(),
                  onChanged: (v) => setState(() => _occupation = v ?? _occupationOptions.first),
                ),
                const SizedBox(height: 10),
                TextField(controller: _addressCtrl, decoration: InputDecoration(labelText: strings.address)),
              ],
            ),
          ),

          Step(
            isActive: _currentStep >= 1,
            state: _currentStep > 1 ? StepState.complete : StepState.indexed,
            title: Text(strings.step2Title, style: const TextStyle(fontWeight: FontWeight.bold)),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(9),
                  ],
                  decoration: InputDecoration(
                    labelText: strings.phone9Digits,
                    prefixText: '+251 ',
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {
                    if (_phoneCtrl.text.length == 9) {
                      setState(() => _otpSent = true);
                      _showMsg(
                        isAm ? 'የማረጋገጫ ኮድ ተልኳል (የሙከራ ኮድ: 123456)' : 'OTP Sent (Demo Code: 123456)',
                        isError: false,
                      );
                    } else {
                      _showMsg(isAm ? 'ባለ 9 አሃዝ ስልክ ያስገቡ' : 'Enter 9-digit phone');
                    }
                  },
                  child: Text(isAm ? 'OTP ኮድ ላክ' : 'Send OTP Code'),
                ),
                if (_otpSent) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _otpCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(6),
                          ],
                          decoration: InputDecoration(
                            labelText: isAm ? 'ባለ 6 አሃዝ OTP ያስገቡ' : 'Enter 6-Digit OTP',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: () {
                          if (_otpCtrl.text.trim().length >= 4) {
                            setState(() => _otpVerified = true);
                            _showMsg(isAm ? 'ስልክ ቁጥር ተረጋግጧል ✓' : 'Phone Verified ✓', isError: false);
                          }
                        },
                        child: Text(_otpVerified ? '✓' : strings.verify),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          Step(
            isActive: _currentStep >= 2,
            state: _currentStep > 2 ? StepState.complete : StepState.indexed,
            title: Text(strings.step3Title, style: const TextStyle(fontWeight: FontWeight.bold)),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _scanBeneficiaryFayda(true),
                        icon: Icon(
                          _benFaydaFrontPath != null ? Icons.check_circle : Icons.credit_card,
                          color: _benFaydaFrontPath != null ? AppTheme.success : AppTheme.gold,
                          size: 18,
                        ),
                        label: Text(
                          isAm ? 'የወራሽ ፋይዳ ፊት Scan' : 'Beneficiary Fayda Front',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _scanBeneficiaryFayda(false),
                        icon: Icon(
                          _benFaydaBackPath != null ? Icons.check_circle : Icons.flip_to_back,
                          color: _benFaydaBackPath != null ? AppTheme.success : AppTheme.gold,
                          size: 18,
                        ),
                        label: Text(
                          isAm ? 'የወራሽ ፋይዳ ጀርባ Scan' : 'Beneficiary Fayda Back',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _benFaydaCtrl,
                  readOnly: _lockBenFayda,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(16),
                  ],
                  decoration: InputDecoration(
                    labelText: strings.faydaFan,
                    suffixIcon: _lockBenFayda ? const Icon(Icons.lock, size: 16, color: AppTheme.gold) : null,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _benFirstCtrl,
                  readOnly: _lockBenName,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\u1200-\u137F\s]')),
                  ],
                  decoration: InputDecoration(
                    labelText: strings.firstName,
                    suffixIcon: _lockBenName ? const Icon(Icons.lock, size: 16, color: AppTheme.gold) : null,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _benFatherCtrl,
                  readOnly: _lockBenName,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\u1200-\u137F\s]')),
                  ],
                  decoration: InputDecoration(
                    labelText: strings.fatherName,
                    suffixIcon: _lockBenName ? const Icon(Icons.lock, size: 16, color: AppTheme.gold) : null,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _benGrandFatherCtrl,
                  readOnly: _lockBenName,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z\u1200-\u137F\s]')),
                  ],
                  decoration: InputDecoration(
                    labelText: strings.grandFatherName,
                    suffixIcon: _lockBenName ? const Icon(Icons.lock, size: 16, color: AppTheme.gold) : null,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _benPhoneCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(9),
                  ],
                  decoration: InputDecoration(labelText: strings.phone9Digits, prefixText: '+251 '),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _benRelation,
                  decoration: InputDecoration(labelText: strings.relationship),
                  items: _relationshipOptions
                      .map((rel) => DropdownMenuItem(value: rel, child: Text(rel)))
                      .toList(),
                  onChanged: (v) => setState(() => _benRelation = v ?? _relationshipOptions.first),
                ),
              ],
            ),
          ),

          Step(
            isActive: _currentStep >= 3,
            title: Text(strings.step4Title, style: const TextStyle(fontWeight: FontWeight.bold)),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.cardNavyLight,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    isAm
                        ? 'የባንክ ሂሳብ ቁጥር (CBE): 1000123456789\nመልሕቅ ገንዘብ ቁጠባና ብድር ኅ/ሥ/ማ'
                        : 'Bank Account (CBE): 1000123456789\nMelhik SACCO Ltd.',
                    style: const TextStyle(color: AppTheme.gold, fontSize: 12),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _regFeeCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                  decoration: InputDecoration(
                    labelText: isAm ? '1. የምዝገባ ክፍያ (ብር)' : '1. Registration Fee (ETB)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _shareFeeCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                  decoration: InputDecoration(
                    labelText: isAm ? '2. የዕጣ / ሼር ክፍያ (ብር)' : '2. Share Capital Payment (ETB)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _savingFeeCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                  decoration: InputDecoration(
                    labelText: isAm ? '3. መደበኛ ቁጠባ (ብር)' : '3. Initial Regular Savings (ETB)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _serviceFeeCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                  decoration: InputDecoration(
                    labelText: isAm ? '4. የሥራ ማስኬጃ ክፍያ (ብር)' : '4. Service / Admin Fee (ETB)',
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppTheme.emerald.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppTheme.gold),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isAm ? 'ጠቅላላ የተከፈለ ድምር (Total):' : 'Total Accounting Sum:',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      Text(
                        '${fmt.format(_totalRegistrationDeposit)} ETB',
                        style: const TextStyle(
                          color: AppTheme.gold,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  onPressed: _scanReceiptScreenshot,
                  icon: const Icon(Icons.receipt_long, color: AppTheme.gold),
                  label: Text(
                    _receiptImgPath == null
                        ? (isAm ? 'የደረሰኝ Screenshot አስገባ (Auto-Fill)' : 'Upload Receipt Screenshot (Auto-Fill)')
                        : (isAm ? 'ደረሰኝ ተነቧል እና ተያይዟል ✓' : 'Receipt Scanned & Attached ✓'),
                  ),
                ),
                if (_receiptImgPath != null) ...[
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.file(File(_receiptImgPath!), height: 90, fit: BoxFit.cover),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: _paymentEthDateCtrl,
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: isAm ? 'የክፍያ ቀን (በኢትዮጵያ ካሌንደር)' : 'Payment Date (Ethiopian Calendar)',
                    suffixIcon: const Icon(Icons.calendar_month, color: AppTheme.gold, size: 18),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _receiptNoCtrl,
                  decoration: InputDecoration(
                    labelText: isAm ? 'የባንክ ደረሰኝ / Transaction ቁጥር' : 'Bank Receipt / Ref No.',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _pinCtrl,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  decoration: InputDecoration(labelText: strings.pin4Digits),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _confirmPinCtrl,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(4),
                  ],
                  decoration: InputDecoration(
                    labelText: isAm ? 'ፒን (PIN) በድጋሚ ያረጋግጡ' : 'Confirm 4-Digit PIN',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
