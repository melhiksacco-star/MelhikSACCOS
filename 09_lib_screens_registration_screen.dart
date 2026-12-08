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

  // Member Front ID Controllers (Amharic & English)
  final _faydaCtrl = TextEditingController();
  final _firstNameAmCtrl = TextEditingController();
  final _fatherNameAmCtrl = TextEditingController();
  final _grandFatherAmCtrl = TextEditingController();
  final _firstNameEnCtrl = TextEditingController();
  final _fatherNameEnCtrl = TextEditingController();
  final _grandFatherEnCtrl = TextEditingController();

  final _dobEthCtrl = TextEditingController();
  final _dobGregCtrl = TextEditingController();
  final _ageCtrl = TextEditingController();
  final _genderAmCtrl = TextEditingController();
  final _genderEnCtrl = TextEditingController();

  // Member Back ID Controllers (Amharic & English)
  final _faydaPhoneCtrl = TextEditingController();
  final _cityAmCtrl = TextEditingController();
  final _subCityAmCtrl = TextEditingController();
  final _woredaAmCtrl = TextEditingController();
  final _cityEnCtrl = TextEditingController();
  final _subCityEnCtrl = TextEditingController();
  final _woredaEnCtrl = TextEditingController();

  // Locks for Member
  bool _lockMemberFront = false;
  bool _lockMemberBack = false;

  String _occupation = 'ምረጡ';
  String? _faydaFrontPath;
  String? _faydaBackPath;
  String? _passportPhotoPath;

  // Step 2: Phone OTP
  final _phoneCtrl = TextEditingController();
  final _otpCtrl = TextEditingController();
  bool _otpSent = false;
  bool _otpVerified = false;

  // Step 3: Beneficiary Controllers (Front & Back)
  final _benFaydaCtrl = TextEditingController();
  final _benFirstAmCtrl = TextEditingController();
  final _benFatherAmCtrl = TextEditingController();
  final _benGrandFatherAmCtrl = TextEditingController();
  final _benFirstEnCtrl = TextEditingController();
  final _benFatherEnCtrl = TextEditingController();
  final _benGrandFatherEnCtrl = TextEditingController();
  final _benDobEthCtrl = TextEditingController();
  final _benDobGregCtrl = TextEditingController();
  final _benAgeCtrl = TextEditingController();
  final _benGenderAmCtrl = TextEditingController();
  final _benGenderEnCtrl = TextEditingController();

  final _benPhoneCtrl = TextEditingController();
  final _benCityAmCtrl = TextEditingController();
  final _benSubCityAmCtrl = TextEditingController();
  final _benWoredaAmCtrl = TextEditingController();
  final _benCityEnCtrl = TextEditingController();
  final _benSubCityEnCtrl = TextEditingController();
  final _benWoredaEnCtrl = TextEditingController();

  bool _lockBenFront = false;
  bool _lockBenBack = false;
  String? _benFaydaFrontPath;
  String? _benFaydaBackPath;
  String _benRelation = 'ምረጡ';

  // Step 4: Payment & Receipt OCR Controllers
  final _regFeeCtrl = TextEditingController(text: '500');
  final _shareFeeCtrl = TextEditingController(text: '1000');
  final _savingFeeCtrl = TextEditingController(text: '1000');
  final _serviceFeeCtrl = TextEditingController(text: '200');
  final _netReceiptAmountCtrl = TextEditingController();
  final _receiptNoCtrl = TextEditingController();
  final _paymentEthDateCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  final _confirmPinCtrl = TextEditingController();
  String? _receiptImgPath;
  bool _lockReceiptFields = false;

  final List<String> _occupationOptions = [
    'ምረጡ',
    'የመንግስት ሰራተኛ',
    'የግል ድርጅት ሰራተኛ',
    'የግል ሥራ',
  ];

  final List<String> _relationshipOptions = [
    'ምረጡ',
    'እናት (ወደላይ)',
    'አባት (ወደላይ)',
    'አያት (ወደላይ)',
    'ልጅ (ወደታች)',
    'የልጅ ልጅ (ወደታች)',
    'የትዳር አጋር (ወደጎን)',
    'ወንድም (ወደጎን)',
    'እህት (ወደጎን)',
    'አጎት / አክስት (ወደጎን)',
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
    _firstNameAmCtrl.dispose();
    _fatherNameAmCtrl.dispose();
    _grandFatherAmCtrl.dispose();
    _firstNameEnCtrl.dispose();
    _fatherNameEnCtrl.dispose();
    _grandFatherEnCtrl.dispose();
    _dobEthCtrl.dispose();
    _dobGregCtrl.dispose();
    _ageCtrl.dispose();
    _genderAmCtrl.dispose();
    _genderEnCtrl.dispose();
    _faydaPhoneCtrl.dispose();
    _cityAmCtrl.dispose();
    _subCityAmCtrl.dispose();
    _woredaAmCtrl.dispose();
    _cityEnCtrl.dispose();
    _subCityEnCtrl.dispose();
    _woredaEnCtrl.dispose();
    _phoneCtrl.dispose();
    _otpCtrl.dispose();
    _benFaydaCtrl.dispose();
    _benFirstAmCtrl.dispose();
    _benFatherAmCtrl.dispose();
    _benGrandFatherAmCtrl.dispose();
    _benFirstEnCtrl.dispose();
    _benFatherEnCtrl.dispose();
    _benGrandFatherEnCtrl.dispose();
    _benDobEthCtrl.dispose();
    _benDobGregCtrl.dispose();
    _benAgeCtrl.dispose();
    _benGenderAmCtrl.dispose();
    _benGenderEnCtrl.dispose();
    _benPhoneCtrl.dispose();
    _benCityAmCtrl.dispose();
    _benSubCityAmCtrl.dispose();
    _benWoredaAmCtrl.dispose();
    _benCityEnCtrl.dispose();
    _benSubCityEnCtrl.dispose();
    _benWoredaEnCtrl.dispose();
    _regFeeCtrl.dispose();
    _shareFeeCtrl.dispose();
    _savingFeeCtrl.dispose();
    _serviceFeeCtrl.dispose();
    _netReceiptAmountCtrl.dispose();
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

  Future<Map<String, String>> _extractFaydaFrontDetails(String imagePath) async {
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

      // Gender Detection
      if (RegExp(r'\b(FEMALE|F)\b', caseSensitive: false).hasMatch(rawText)) {
        result['genderEn'] = 'Female';
        result['genderAm'] = 'ሴት';
      } else if (RegExp(r'\b(MALE|M)\b', caseSensitive: false).hasMatch(rawText)) {
        result['genderEn'] = 'Male';
        result['genderAm'] = 'ወንድ';
      }

      // DOB & Age Calculation
      final dobMatch = RegExp(
        r'(\d{4}[\/\-]\d{2}[\/\-]\d{2}|\d{2}[\/\-]\d{2}[\/\-]\d{4}|\d{1,2}\s+[A-Za-z]{3,9}\s+\d{4})',
      ).firstMatch(rawText);
      if (dobMatch != null) {
        result['dobGreg'] = dobMatch.group(0)!;
        final yearMatch = RegExp(r'(19|20)\d{2}').firstMatch(result['dobGreg']!);
        if (yearMatch != null) {
          final birthYear = int.tryParse(yearMatch.group(0)!);
});
} else {
final parsed = await _extractFaydaBackDetails(picked.path);
if (!mounted) return;
setState(() {
if (parsed['phone'] != null) {
_faydaPhoneCtrl.text = parsed['phone']!;
_phoneCtrl.text = parsed['phone']!;
}
_cityAmCtrl.text = parsed['cityAm'] ?? 'አዲስ አበባ';
_subCityAmCtrl.text = parsed['subCityAm'] ?? 'ቦሌ';
_woredaAmCtrl.text = parsed['woredaAm'] ?? '03';
_cityEnCtrl.text = parsed['cityEn'] ?? 'Addis Ababa';
_subCityEnCtrl.text = parsed['subCityEn'] ?? 'Bole';
_woredaEnCtrl.text = parsed['woredaEn'] ?? '03';
_lockMemberBack = true;
});
}
}
Future _scanBeneficiaryFayda(bool isFront) async {
final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
if (picked == null) return;
setState(() {
if (isFront) {
_benFaydaFrontPath = picked.path;
} else {
_benFaydaBackPath = picked.path;
}
});
if (isFront) {
final parsed = await _extractFaydaFrontDetails(picked.path);
if (!mounted) return;
setState(() {
_benFaydaCtrl.text = parsed['fan'] ?? _benFaydaCtrl.text;
_benFirstEnCtrl.text = parsed['firstNameEn'] ?? _benFirstEnCtrl.text;
_benFatherEnCtrl.text = parsed['fatherNameEn'] ?? _benFatherEnCtrl.text;
_benGrandFatherEnCtrl.text = parsed['grandFatherEn'] ?? _benGrandFatherEnCtrl.text;
_benFirstAmCtrl.text = parsed['firstNameAm'] ?? _benFirstAmCtrl.text;
_benFatherAmCtrl.text = parsed['fatherNameAm'] ?? _benFatherAmCtrl.text;
_benGrandFatherAmCtrl.text = parsed['grandFatherAm'] ?? _benGrandFatherAmCtrl.text;
_benDobGregCtrl.text = parsed['dobGreg'] ?? _benDobGregCtrl.text;
_benDobEthCtrl.text = parsed['dobEth'] ?? _benDobEthCtrl.text;
_benAgeCtrl.text = parsed['age'] ?? _benAgeCtrl.text;
_benGenderEnCtrl.text = parsed['genderEn'] ?? 'Female';
_benGenderAmCtrl.text = parsed['genderAm'] ?? 'ሴት';
_lockBenFront = true;
});
} else {
final parsed = await _extractFaydaBackDetails(picked.path);
if (!mounted) return;
setState(() {
if (parsed['phone'] != null) _benPhoneCtrl.text = parsed['phone']!;
_benCityAmCtrl.text = parsed['cityAm'] ?? 'አዲስ አበባ';
_benSubCityAmCtrl.text = parsed['subCityAm'] ?? 'ቦሌ';
_benWoredaAmCtrl.text = parsed['woredaAm'] ?? '03';
_benCityEnCtrl.text = parsed['cityEn'] ?? 'Addis Ababa';
_benSubCityEnCtrl.text = parsed['subCityEn'] ?? 'Bole';
_benWoredaEnCtrl.text = parsed['woredaEn'] ?? '03';
_lockBenBack = true;
});
}
}
Future _scanReceiptScreenshot() async {
final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
if (picked == null) return;
setState(() => _receiptImgPath = picked.path);
try {
final inputImage = InputImage.fromFilePath(picked.path);
final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
final recognized = await recognizer.processImage(inputImage);
await recognizer.close();
final text = recognized.text;
final missingFields = [];
// 1. Receipt Number Extraction
final refMatch = RegExp(r'\b(FT[A-Z0-9]{8,14}|[A-Z]{2,3}[0-9]{8,14}|[0-9]{10,16})\b').firstMatch(text);
if (refMatch != null) {
_receiptNoCtrl.text = refMatch.group(0)!;
} else {
_receiptNoCtrl.clear();
missingFields.add('የደረሰኝ ቁጥር (Receipt No.)');
}
// 2. Date Extraction
  return;
}
if (_occupation == 'ምረጡ') {
_showMsg(isAm ? 'እባክዎ የሥራ ዘርፍ ይምረጡ' : 'Please select your occupation');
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
if (_benFaydaCtrl.text.trim().length != 16) {
_showMsg(isAm ? 'እባክዎ የወራሽ ፋይዳ ፊት ለፊት Scan ያድርጉ' : 'Please scan Beneficiary Fayda Front ID');
return;
}
if (_benRelation == 'ምረጡ') {
_showMsg(isAm ? 'እባክዎ የዝምድና አይነት ይምረጡ' : 'Please select relationship');
return;
}
setState(() => _currentStep = 3);
} else if (_currentStep == 3) {
final missing = [];
if (_paymentEthDateCtrl.text.trim().isEmpty) missing.add('የክፍያ ቀን');
if (_receiptNoCtrl.text.trim().isEmpty) missing.add('የደረሰኝ ቁጥር');
if (_netReceiptAmountCtrl.text.trim().isEmpty) missing.add('የተጣራ የገንዘብ መጠን');
if (missing.isNotEmpty) {
_showMsg('የጎደለ መረጃ አለ (${missing.join('፣ ')})። እባክዎ አሟሉ!');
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
final fullAddress = '${_cityAmCtrl.text} / ${_subCityAmCtrl.text} / ወረዳ ${_woredaAmCtrl.text}';
final member = MemberModel(
id: newId,
firstName: _firstNameAmCtrl.text.trim().isNotEmpty ? _firstNameAmCtrl.text.trim() : _firstNameEnCtrl.text.trim(),
fatherName: _fatherNameAmCtrl.text.trim().isNotEmpty ? _fatherNameAmCtrl.text.trim() : _fatherNameEnCtrl.text.trim(),
grandFatherName: _grandFatherAmCtrl.text.trim().isNotEmpty ? _grandFatherAmCtrl.text.trim() : _grandFatherEnCtrl.text.trim(),
faydaFan: _faydaCtrl.text.trim(),
phone: _phoneCtrl.text.trim(),
dob: '${_dobEthCtrl.text} (${_dobGregCtrl.text})',
age: int.tryParse(_ageCtrl.text.trim()) ?? 25,
gender: _genderAmCtrl.text.trim().isNotEmpty ? _genderAmCtrl.text.trim() : 'ወንድ',
address: fullAddress,
occupation: _occupation,
pin: _pinCtrl.text.trim(),
isAdmin: false,
isApproved: false,
photoPath: _passportPhotoPath,
benFirstName: _benFirstAmCtrl.text.trim().isNotEmpty ? _benFirstAmCtrl.text.trim() : _benFirstEnCtrl.text.trim(),
benFatherName: _benFatherAmCtrl.text.trim().isNotEmpty ? _benFatherAmCtrl.text.trim() : _benFatherEnCtrl.text.trim(),
benGrandFatherName: _benGrandFatherAmCtrl.text.trim().isNotEmpty ? _benGrandFatherAmCtrl.text.trim() : _benGrandFatherEnCtrl.text.trim(),
benFaydaFan: _benFaydaCtrl.text.trim(),
benGender: _benGenderAmCtrl.text.trim().isNotEmpty ? _benGenderAmCtrl.text.trim() : 'ሴት',
benPhone: _benPhoneCtrl.text.trim(),
benRelationship: _benRelation,
);

final provider = context.watch();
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

'Grandfather')),
],
),
const SizedBox(height: 10),
const Text('የትውልድ ቀን እና ዕድሜ (ጎን ለጎን)', style: TextStyle(fontSize: 11, color: AppTheme.gold)),
const SizedBox(height: 6),
Row(
children: [
Expanded(flex: 3, child: _lockedField(_dobEthCtrl, 'የትውልድ ቀን (ኢትዮጵያ)')),
const SizedBox(width: 6),
Expanded(flex: 3, child: _lockedField(_dobGregCtrl, 'DOB (Gregorian)')),
const SizedBox(width: 6),
Expanded(flex: 2, child: _lockedField(_ageCtrl, 'ዕድሜ / Age')),
],
),
const SizedBox(height: 10),
const Text('ጾታ / Gender (በሁለት ጎን ለጎን ሳጥኖች)', style: TextStyle(fontSize: 11, color: AppTheme.gold)),
const SizedBox(height: 6),
Row(
children: [
Expanded(child: _lockedField(_genderAmCtrl, 'ጾታ (አማርኛ)')),
const SizedBox(width: 8),
Expanded(child: _lockedField(_genderEnCtrl, 'Gender (English)')),
],
),
const SizedBox(height: 12),
const Text('የፋይዳ ጀርባ መረጃ (ስልክ እና አድራሻ)', style: TextStyle(fontSize: 11, color: AppTheme.gold)),
const SizedBox(height: 6),
_lockedField(_faydaPhoneCtrl, 'ከፋይዳ የተወሰደ ስልክ ቁጥር'),
const SizedBox(height: 8),
Row(
children: [
Expanded(child: _lockedField(_cityAmCtrl, 'ከተማ')),
const SizedBox(width: 6),
Expanded(child: _lockedField(_subCityAmCtrl, 'ክፍለ ከተማ')),
const SizedBox(width: 6),
Expanded(child: _lockedField(_woredaAmCtrl, 'ወረዳ')),
],
),
const SizedBox(height: 8),
Row(
children: [
Expanded(child: _lockedField(_cityEnCtrl, 'City')),
const SizedBox(width: 6),
Expanded(child: _lockedField(_subCityEnCtrl, 'Sub-City')),
const SizedBox(width: 6),
Expanded(child: _lockedField(_woredaEnCtrl, 'Woreda')),
],
),
const SizedBox(height: 12),
DropdownButtonFormField(
value: _occupation,
decoration: InputDecoration(labelText: isAm ? 'የሥራ ዘርፍ' : 'Occupation'),
items: _occupationOptions
.map((occ) => DropdownMenuItem(value: occ, child: Text(occ)))
.toList(),
onChanged: (v) => setState(() => _occupation = v ?? 'ምረጡ'),
),
],
),
),

Expanded(child: _lockedField(_benWoredaEnCtrl, 'Woreda')),
],
),
const SizedBox(height: 12),
DropdownButtonFormField(
value: _benRelation,
decoration: InputDecoration(labelText: isAm ? 'የዝምድና አይነት' : 'Relationship'),
items: _relationshipOptions
.map((rel) => DropdownMenuItem(value: rel, child: Text(rel)))
.toList(),
onChanged: (v) => setState(() => _benRelation = v ?? 'ምረጡ'),
),
],
),
),

& Attached ✓'),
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
controller: _netReceiptAmountCtrl,
readOnly: true,
decoration: InputDecoration(
labelText: isAm
? 'የተጣራ የተከፈለ የገንዘብ መጠን (Service Charge ተቀንሶ)'
: 'Net Paid Amount (Excl. Service Charge)',
suffixIcon: const Icon(Icons.lock, color: AppTheme.gold, size: 18),
),
),
const SizedBox(height: 10),
TextField(
controller: _paymentEthDateCtrl,
readOnly: true,
decoration: InputDecoration(
labelText: isAm ? 'የክፍያ ቀን (በኢትዮጵያ ካሌንደር - የተቆለፈ)' : 'Payment Date (Locked)',
suffixIcon: const Icon(Icons.lock, color: AppTheme.gold, size: 18),
),
),
const SizedBox(height: 10),
TextField(
controller: _receiptNoCtrl,
readOnly: true,
decoration: InputDecoration(
labelText: isAm ? 'የባንክ ደረሰኝ / Transaction ቁጥር (የተቆለፈ)' : 'Bank Receipt No. (Locked)',
suffixIcon: const Icon(Icons.lock, color: AppTheme.gold, size: 18),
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


















  




  



  
  
