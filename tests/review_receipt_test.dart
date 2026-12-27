import 'dart:convert';
import 'dart:io';
import '../examples/review_receipt.dart';

void expect(bool condition, String message) {
  if (!condition) throw StateError(message);
}

void main() {
  final fixture = File('fixtures/receipt.json').readAsStringSync();
  final complete = prepareForReview(fixture);
  expect((complete['needsReview'] as List).isEmpty, 'Valid fields need no correction.');
  expect(complete['requiresConfirmation'] == true, 'Validation is not user confirmation.');
  final missing = prepareForReview(File('fixtures/missing-total.json').readAsStringSync());
  expect((missing['needsReview'] as List).contains('total'), 'Unreadable total flagged.');
  expect((missing['values'] as Map)['total'] == null, 'No invented total.');
  final bad = jsonDecode(fixture) as Map<String, dynamic>;
  bad['total'] = 'not a price';
  bad['date'] = '2026-02-31';
  final invalid = prepareForReview(jsonEncode(bad));
  expect((invalid['needsReview'] as List).contains('total'), 'Invalid total flagged.');
  expect((invalid['needsReview'] as List).contains('date'), 'Invalid date flagged.');
  try {
    prepareForReview('[]');
    throw StateError('Array should not be accepted.');
  } on FormatException {
    // Expected.
  }
  print('Passed 4 receipt review scenarios.');
}
