import 'money.dart';

/// Reading JSON that came from another device. Anything odd becomes a [FormatException].

Never _bad(String field) => throw FormatException('bad $field');

String readText(Map<String, dynamic> json, String field, {int max = 300}) {
  final value = json[field];
  return value is String && value.isNotEmpty && value.length <= max ? value : _bad(field);
}

int readInt(Map<String, dynamic> json, String field, {int min = 0, int max = 1000000}) {
  final value = json[field];
  return value is int && value >= min && value <= max ? value : _bad(field);
}

int readMoney(Map<String, dynamic> json, String field) => readInt(json, field, max: maxMoney);

DateTime readTime(Map<String, dynamic> json, String field) =>
    DateTime.tryParse(readText(json, field))?.toUtc() ?? _bad(field);

List<Map<String, dynamic>> readList(Map<String, dynamic> json, String field, {int max = 1000}) {
  final value = json[field];
  if (value is! List || value.length > max) _bad(field);
  return [for (final item in value) item is Map ? item.cast<String, dynamic>() : _bad(field)];
}
