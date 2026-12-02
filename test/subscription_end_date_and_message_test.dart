import 'package:ashur/core/services/whatsapp_service.dart';
import 'package:ashur/features/subscriptions/domain/entities/subscription_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Subscription end dates', () {
    test('yearly subscription ends the day before its renewal anniversary', () {
      final startDate = DateTime(2026, 12, 1, 10);

      final endDate = SubscriptionEntity.calculateEndDate(
        startDate,
        'yearly',
        null,
      );

      expect(endDate, DateTime(2027, 11, 30, 10));
    });

    test('custom duration includes its start day', () {
      final startDate = DateTime(2026, 12, 1, 10);

      final endDate = SubscriptionEntity.calculateEndDate(
        startDate,
        'custom',
        1,
      );

      expect(endDate, startDate);
    });
  });

  test('subscription invoice message includes discount only once', () {
    final message = WhatsAppService.createSubscriptionFromInvoiceMessage(
      customerName: 'عميل',
      subscriptionName: 'سنوي',
      subscriptionType: 'أساسي',
      duration: 'سنة',
      startDate: DateTime(2026, 12, 1),
      endDate: DateTime(2027, 11, 30),
      basePrice: 110,
      finalPrice: 100,
      invoiceNumber: 'SUB-1',
      organizationName: 'المؤسسة',
      discountAmount: 10,
    );

    expect('الخصم:'.allMatches(message), hasLength(1));
  });
}
