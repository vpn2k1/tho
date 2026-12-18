import 'parse_number.dart';

/// Form validator for a required number. [vi] picks the message language.
String? numberError(bool vi, String? text,
    {bool small = false, bool zeroOk = false, double? max}) {
  if (text == null || text.trim().isEmpty)
    return vi ? 'Bắt buộc nhập' : 'Required';
  final v = parseNumber(text, small: small);
  if (v == null) return vi ? 'Số không hợp lệ' : 'Not a valid number';
  if (v < 0) return vi ? 'Không được âm' : 'Cannot be negative';
  if (v == 0 && !zeroOk) return vi ? 'Phải lớn hơn 0' : 'Must be above 0';
  if (max != null && v > max) return vi ? 'Tối đa $max' : 'Max $max';
  return null;
}

String? requiredText(bool vi, String? t) => (t == null || t.trim().isEmpty)
    ? (vi ? 'Bắt buộc nhập' : 'Required')
    : null;
