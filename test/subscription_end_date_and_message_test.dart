import 'package:ashur/core/services/whatsapp_service.dart';
import 'package:ashur/features/subscriptions/domain/entities/subscription_entity.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Subscription end dates', () {
    test('an end time equal to now is already expired', () {
      final now = DateTime.now();
      final subscription = SubscriptionEntity(
        id: 'expired-at-boundary',
        name: 'سنوي',
        type: 'أساسي',
        price: 100,
        duration: 'yearly',
        status: 'active',
        startDate: now.subtract(const Duration(days: 365)),
        endDate: now,
        organizationEmail: 'org@example.com',
        createdAt: now,
        updatedAt: now,
        createdBy: 'admin',
      );

      expect(subscription.isExpired, isTrue);
      expect(subscription.daysRemaining, -1);
      expect(subscription.isExpiringSoon, isFalse);
    });

    test('yearly subscription expires at the same time on its anniversary', () {
      final startDate = DateTime(2026, 12, 1, 10);

      final endDate = SubscriptionEntity.calculateEndDate(
        startDate,
        'yearly',
        null,
      );

      expect(endDate, DateTime(2027, 12, 1, 10));
    });

    test('custom duration preserves the start time at its due date', () {
      final startDate = DateTime(2026, 12, 1, 10);

      final endDate = SubscriptionEntity.calculateEndDate(
        startDate,
        'custom',
        1,
      );

      expect(endDate, startDate.add(const Duration(days: 1)));
    });
  });

  test('subscription invoice message includes discount only once', () {
    final message = WhatsAppService.createSubscriptionFromInvoiceMessage(
      customerName: 'عميل',
      subscriptionName: 'سنوي',
      subscriptionType: 'أساسي',
      duration: 'سنة',
      startDate: DateTime(2026, 12, 1),
      endDate: DateTime(2027, 12, 1),
      basePrice: 110,
      finalPrice: 100,
      invoiceNumber: 'SUB-1',
      organizationName: 'المؤسسة',
      discountAmount: 10,
    );

    expect('الخصم:'.allMatches(message), hasLength(1));
  });

  test(
    'yearly subscription message shows the saved end date and one discount',
    () {
      final startDate = DateTime(2026, 12, 1, 10);
      final endDate = SubscriptionEntity.calculateEndDate(
        startDate,
        'yearly',
        null,
      );
      final message = WhatsAppService.createSubscriptionFromInvoiceMessage(
        customerName: 'عميل',
        subscriptionName: 'سنوي',
        subscriptionType: 'أساسي',
        duration: 'سنة',
        startDate: startDate,
        endDate: endDate,
        basePrice: 110,
        finalPrice: 100,
        invoiceNumber: 'SUB-2',
        organizationName: 'المؤسسة',
        discountAmount: 10,
      );

      expect(message, contains('تاريخ البداية: 2026-12-01 10:00'));
      expect(message, contains('تاريخ النهاية: 2027-12-01 10:00'));
      expect('الخصم:'.allMatches(message), hasLength(1));
      expect(message, contains('السعر النهائي: 100 دينار'));
    },
  );
}
