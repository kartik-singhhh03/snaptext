import 'package:flutter_test/flutter_test.dart';
import 'package:snaptext/services/forms/field_validators.dart';

void main() {
  test('phone with letter O warns without rewriting', () {
    final w = FieldValidators.inspect('98765O43210');
    expect(w, isNotNull);
    expect(w!.kind, FieldWarningKind.phone);
    expect(w.raw, '98765O43210');
  });

  test('plausible amount without letter confusion is quiet', () {
    expect(FieldValidators.inspect('₹1,250.00'), isNull);
  });

  test('date-like incomplete month warns', () {
    final w = FieldValidators.inspect('12/55/2026');
    expect(w, isNotNull);
    expect(w!.kind, FieldWarningKind.date);
  });
}
