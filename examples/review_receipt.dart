import 'dart:convert';
import 'dart:io';

/// Independent illustration of the human-review boundary; no AI/network call.
Map<String, Object?> prepareForReview(String json) {
  final raw = jsonDecode(json);
  if (raw is! Map<String, dynamic>) {
    throw const FormatException('Expected a single JSON object.');
  }
  const fields = ['merchant', 'date', 'currency', 'total', 'receiptNumber'];
  final values = <String, String?>{};
  final needsReview = <String>[];
  for (final field in fields) {
    final candidate = raw[field];
    String? value = candidate is String ? candidate.trim() : null;
    if (value == null || value.isEmpty) {
      value = null;
    } else if (field == 'currency' && !RegExp(r'^[A-Z]{3}$').hasMatch(value)) {
      value = null;
    } else if (field == 'total' && !RegExp(r'^\d+\.\d{2}$').hasMatch(value)) {
      value = null;
    } else if (field == 'date') {
      final parsed = DateTime.tryParse(value);
      if (parsed == null || parsed.toIso8601String().split('T').first != value) {
        value = null;
      }
    }
    values[field] = value;
    if (value == null) needsReview.add(field);
  }
  return {'values': values, 'needsReview': needsReview, 'requiresConfirmation': true};
}

void main(List<String> args) {
  if (args.length != 1) {
    stderr.writeln('Usage: dart run examples/review_receipt.dart <receipt.json>');
    exitCode = 2;
    return;
  }
  try {
    final result = prepareForReview(File(args.single).readAsStringSync());
    stdout.writeln(const JsonEncoder.withIndent('  ').convert(result));
  } catch (error) {
    stderr.writeln('Could not validate the receipt input: $error');
    exitCode = 1;
  }
}
