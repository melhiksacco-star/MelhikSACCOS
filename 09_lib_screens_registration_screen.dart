import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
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

  // Step 1: Member Info & Fayda KYC
  final _faydaCtrl = TextEditingController();
  final _firstNameCtrl = TextEditingController();
  final _fatherNameCtrl = TextEditingController();
  final _grandFatherCtrl = TextEditingController();
  final _dobCtrl = TextEditingController(text: '01/Jan/1995');
  final _ageCtrl = TextEditingController(text: '31');
  final _addressCtrl = TextEditingController();
  final _occupationCtrl = TextEditingController();
  String _gender = 'ወንድ';
  bool _faydaVerified = false;
  String? _faydaFrontPath;
  String? _faydaBackPath;
  String? _passportPhotoPath;

  // Step 2: Phone & OTP
  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  bool _otpSent = false;
  bool _otpVerified = false;

  // Step 3: Beneficiary
  final _benFirstCtrl = TextEditingController();
  final _benFatherCtrl = TextEditingController();
  final _benGrandFatherCtrl = TextEditingController();
  final _benFaydaCtrl = TextEditingController();
  final _benPhoneCtrl = TextEditingController();
  String _benGender = 'ሴት';
  String _benRelation = 'እህት / ወንድም';

  // Step 4: Payment & PIN
  final _regAmountCtrl = TextEditingController(text: '500');
  final _receiptNoCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  final _confirmPinCtrl = TextEditingController();
  String? _receiptImgPath;

  @override
  void dispose() {
    _faydaCtrl.dispose();
    _firstNameCtrl.dispose();
    _fatherNameCtrl.dispose();
    _grandFatherCtrl.dispose();
    _dobCtrl.dispose();
    _ageCtrl.dispose();
    _addressCtrl.dispose();
    _occupationCtrl.dispose();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    _benFirstCtrl.dispose();
    _benFatherCtrl.dispose();
    _benGrandFatherCtrl.dispose();
    _benFaydaCtrl.dispose();
    _benPhoneCtrl.dispose();
    _regAmountCtrl.dispose();
    _receiptNoCtrl.dispose();
    _pinCtrl.dispose();
    _confirmPinCtrl.dispose();
    super.dispose();
  }

  Future<void> _scanFaydaCard(bool isFront) async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image == null) return;

    setState(() {
      if (isFront) {
        _faydaFrontPath = image.path;
      } else {
        _faydaBackPath = image.path;
      }
    });

    try {
      final inputImage = InputImage.fromFilePath(image.path);
      final textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final RecognizedText recognizedText = await textRecognizer.processImage(inputImage);
      await textRecognizer.close();

      final digitsOnly = recognizedText.text.replaceAll(RegExp(r'[^0-9]'), '');
      final match = RegExp(r'\d{16}').firstMatch(digitsOnly);
      if (match != null && _faydaCtrl.text.isEmpty) {
        setState(() {
          _faydaCtrl.text = match.group(0)!;
        });
      }
    } catch (_) {}
  }

  Future<void> _pickImage(Function(String) onPicked) async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => onPicked(image.path));
    }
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
    final amount = double.tryParse(_regAmountCtrl.text.trim()) ?? 500.0;

    final member = MemberModel(
      id: newId,
      firstName: _firstNameCtrl.text.trim(),
      fatherName: _fatherNameCtrl.text.trim(),
      grandFatherName: _grandFatherCtrl.text.trim(),
      faydaFan: _faydaCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      dob: _dobCtrl.text.trim(),
      age: int.tryParse(_ageCtrl.text.trim()) ?? 25,
      gender: _gender,
      address: _addressCtrl.text.trim().isEmpty ? 'አዲስ አበባ' : _addressCtrl.text.trim(),
      occupation: _occupationCtrl.text.trim().isEmpty ? 'የግል ሥራ' : _occupationCtrl.text.trim(),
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

    final regPayment = PaymentRequestModel(
      id: 'PAY-${DateTime.now().millisecondsSinceEpoch}',
      memberId: newId,
      memberName: member.fullName,
      type: 'registration',
      amount: amount,
      receiptNo: _receiptNoCtrl.text.trim(),
      date: DateFormat('dd/MMM/yyyy').format(DateTime.now()),
      receiptImagePath: _receiptImgPath,
      isApproved: false,
    );

    provider.registerMember(member, initialPayment: regPayment);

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
                        onPressed: () => _scanFaydaCard(true),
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
                        onPressed: () => _scanFaydaCard(false),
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
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _faydaCtrl,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(16),
                        ],
                        decoration: InputDecoration(labelText: strings.faydaFan),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () {
                        if (_faydaCtrl.text.length == 16) {
                          setState(() => _faydaVerified = true);
                          _showMsg(isAm ? 'ፋይዳ ተረጋግጧል!' : 'Fayda Verified!', isError: false);
                        } else {
                          _showMsg(isAm ? '16 አሃዝ ያስገቡ' : 'Enter 16 digits');
                        }
                      },
                      child: Text(_faydaVerified ? '✓' : strings.verify),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(controller: _firstNameCtrl, decoration: InputDecoration(labelText: strings.firstName)),
                const SizedBox(height: 10),
                TextField(controller: _fatherNameCtrl, decoration: InputDecoration(labelText: strings.fatherName)),
                const SizedBox(height: 10),
                TextField(controller: _grandFatherCtrl, decoration: InputDecoration(labelText: strings.grandFatherName)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(controller: _dobCtrl, decoration: InputDecoration(labelText: strings.dob)),
                    ),
                    const SizedBox(width: 10),
                    SizedBox(
                      width: 90,
                      child: TextField(
                        controller: _ageCtrl,
                        keyboardType: TextInputType.number,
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
                TextField(controller: _addressCtrl, decoration: InputDecoration(labelText: strings.address)),
                const SizedBox(height: 10),
                TextField(controller: _occupationCtrl, decoration: InputDecoration(labelText: strings.occupation)),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => _pickImage((p) => _passportPhotoPath = p),
                  icon: const Icon(Icons.photo_camera, color: AppTheme.gold),
                  label: Text(
                    _passportPhotoPath == null
                        ? strings.attachPassport
                        : (isAm ? 'ፎቶ ተያይዟል ✓' : 'Photo Attached ✓'),
                  ),
                ),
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
              children: [
                TextField(controller: _benFirstCtrl, decoration: InputDecoration(labelText: strings.firstName)),
                const SizedBox(height: 10),
                TextField(controller: _benFatherCtrl, decoration: InputDecoration(labelText: strings.fatherName)),
                const SizedBox(height: 10),
                TextField(controller: _benGrandFatherCtrl, decoration: InputDecoration(labelText: strings.grandFatherName)),
                const SizedBox(height: 10),
                TextField(
                  controller: _benFaydaCtrl,
                  keyboardType: TextInputType.number,
                  inputFormatters: [LengthLimitingTextInputFormatter(16)],
                  decoration: InputDecoration(labelText: strings.faydaFan),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  value: _benGender,
                  decoration: InputDecoration(labelText: strings.gender),
                  items: [
                    DropdownMenuItem(value: 'ወንድ', child: Text(strings.male)),
                    DropdownMenuItem(value: 'ሴት', child: Text(strings.female)),
                  ],
                  onChanged: (v) => setState(() => _benGender = v ?? 'ሴት'),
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
                TextField(
                  onChanged: (v) => _benRelation = v,
                  decoration: InputDecoration(
                    labelText: strings.relationship,
                    hintText: isAm ? 'ለምሳሌ፡ ባለቤት፣ ልጅ፣ እህት' : 'e.g. Spouse, Child, Sibling',
                  ),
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
                  controller: _regAmountCtrl,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: isAm ? 'የመመዝገቢያ ክፍያ መጠን (ብር)' : 'Registration Fee (ETB)',
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _receiptNoCtrl,
                  decoration: InputDecoration(
                    labelText: isAm ? 'የባንክ ደረሰኝ / Transaction ቁጥር' : 'Bank Receipt / Ref No.',
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => _pickImage((p) => _receiptImgPath = p),
                  icon: const Icon(Icons.receipt_long, color: AppTheme.gold),
                  label: Text(
                    _receiptImgPath == null
                        ? (isAm ? 'የደረሰኝ ፎቶ አያይዝ' : 'Attach Receipt Screenshot')
                        : (isAm ? 'ደረሰኝ ተያይዟል ✓' : 'Receipt Attached ✓'),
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
