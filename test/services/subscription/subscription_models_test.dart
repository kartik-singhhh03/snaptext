import 'package:flutter_test/flutter_test.dart';
import 'package:snaptext/services/subscription/fake_subscription_service.dart';
import 'package:snaptext/services/subscription/subscription_models.dart';

void main() {
  test('annual savings uses live store prices only', () {
    final offering = sampleOffering(monthly: 99, annual: 699);
    final label = annualSavingsLabel(
      monthly: offering.monthly,
      annual: offering.annual,
    );
    expect(label, isNotNull);
    expect(label, contains('Save about'));
  });

  test('annual savings hidden when annual is not cheaper', () {
    final offering = sampleOffering(monthly: 99, annual: 1200);
    expect(
      annualSavingsLabel(
        monthly: offering.monthly,
        annual: offering.annual,
      ),
      isNull,
    );
  });

  test('fake service purchase activates Pro only on success', () async {
    final service = FakeSubscriptionService(
      initialStatus: ProEntitlementStatus.inactive,
      purchaseResult: PurchaseOutcome.success(proActive: true),
      offering: sampleOffering(),
    );
    final package = service.offering!.annual!;
    final outcome = await service.purchase(package);
    expect(outcome.kind, PurchaseOutcomeKind.success);
    expect(service.isProActive, isTrue);
  });

  test('fake service cancellation does not activate Pro', () async {
    final service = FakeSubscriptionService(
      initialStatus: ProEntitlementStatus.inactive,
      purchaseResult: PurchaseOutcome.cancelled,
      offering: sampleOffering(),
    );
    await service.purchase(service.offering!.monthly!);
    expect(service.isProActive, isFalse);
  });

  test('restore empty keeps inactive', () async {
    final service = FakeSubscriptionService(
      initialStatus: ProEntitlementStatus.inactive,
      restoreResult: const RestoreOutcome(
        proActive: false,
        message: 'none',
      ),
    );
    final outcome = await service.restorePurchases();
    expect(outcome.proActive, isFalse);
    expect(service.status, ProEntitlementStatus.inactive);
  });

  test('notConfigured initialize path', () async {
    final service = FakeSubscriptionService(
      initialStatus: ProEntitlementStatus.notConfigured,
    );
    await service.initialize();
    expect(service.status, ProEntitlementStatus.notConfigured);
  });
}
