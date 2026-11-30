import 'package:ashur/features/inventory/domain/entities/product_entity.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../settings_service.dart';
import '../push_notification_service.dart';
import '../section_badge_service.dart';
import '../section_notification_service.dart';
import 'section_notification_support.dart';

class InventorySectionNotificationService {
  InventorySectionNotificationService._();

  static Future<void> checkAndNotify(List<ProductEntity> products) async {
    if (!await SectionNotificationSupport.isSectionEnabled('inventory')) return;
    final summary = SectionBadgeService.buildInventorySummary(products);
    if (!summary.hasUrgentItems) return;

    final shown = await SectionNotificationSupport.getShownList('inventory');
    var changed = false;
    for (final product in summary.urgentProducts) {
      final isOut = product.isOutOfStock;
      final key = 'prod_${product.id}_${isOut ? 'out' : 'low'}';
      if (!await SectionNotificationSupport.shouldShowReminder(
        'inventory',
        key,
        shown,
      )) {
        continue;
      }
      final typeEnabled =
          await SectionNotificationSupport.isNotificationEnabled(
            'inventory',
            isOut
                ? 'inventory_alert_out_of_stock'
                : 'inventory_alert_low_stock',
          );
      final settings = await SettingsService.getInventorySettings();
      final sectionTypeEnabled =
          settings[isOut
                  ? 'inventoryAlertOutOfStockEnabled'
                  : 'inventoryAlertLowStockEnabled']
              as bool? ??
          true;
      if (!typeEnabled || !sectionTypeEnabled) continue;

      await PushNotificationService.showLocalInventoryAlert(
        title: isOut ? '🚨 نفاد كمية مادة' : '⚠️ تنبيه مخزون منخفض',
        message: isOut
            ? 'المادة "${product.name}" نفدت تماماً من المخزون!'
            : 'المادة "${product.name}" متبقي منها ${product.quantity} فقط (الحد الأدنى: ${product.minQuantity.toStringAsFixed(0)})',
        notificationId: SectionNotificationSupport.generateId(
          product.id,
          'prod_$isOut',
        ),
      );
      shown[key] = DateTime.now().millisecondsSinceEpoch;
      changed = true;
    }
    if (changed) {
      await SectionNotificationSupport.saveShownList('inventory', shown);
    }
  }

  static Future<void> notifyNew(
    ProductEntity product, {
    String? createdBy,
  }) async {
    if (!await SectionNotificationSupport.isNotificationEnabled(
      'inventory',
      'inventory_notify_new',
    )) {
      return;
    }
    if (createdBy != null && createdBy.isNotEmpty) {
      final currentUser = FirebaseAuth.instance.currentUser;
      if (currentUser != null && currentUser.uid == createdBy) return;
    }
    await PushNotificationService.showLocalInventoryAlert(
      title: '📦 إضافة مادة جديدة',
      message:
          'تمت إضافة المادة "${product.name}" بكمية (${product.quantity}) إلى المخزون',
      notificationId: SectionNotificationSupport.generateId(
        product.id,
        'new_prod',
      ),
    );
  }

  static Future<void> notifyQuantityStatus(ProductEntity product) async {
    if (product.isOutOfStock) {
      await notifyOutOfStock(product);
    } else if (product.isLowStock) {
      await notifyLowStock(product);
    }
  }

  static Future<void> notifyOutOfStock(ProductEntity product) async {
    if (!await SectionNotificationSupport.isNotificationEnabled(
      'inventory',
      'inventory_alert_out_of_stock',
    )) {
      return;
    }
    await PushNotificationService.showLocalInventoryAlert(
      title: '🚨 نفاد كمية مادة',
      message: 'المادة "${product.name}" نفدت تماماً من المستودع!',
      notificationId: SectionNotificationSupport.generateId(
        product.id,
        'out_prod',
      ),
    );
  }

  static Future<void> notifyLowStock(ProductEntity product) async {
    if (!await SectionNotificationSupport.isNotificationEnabled(
      'inventory',
      'inventory_alert_low_stock',
    )) {
      return;
    }
    await PushNotificationService.showLocalInventoryAlert(
      title: '⚠️ تنبيه مخزون منخفض',
      message:
          'المادة "${product.name}" متبقي منها ${product.quantity} فقط (الحد الأدنى: ${product.minQuantity.toStringAsFixed(0)})',
      notificationId: SectionNotificationSupport.generateId(
        product.id,
        'low_prod',
      ),
    );
  }
}

/// جذر توافق backward للمخزون — يُعادل InventorySectionNotificationService.
class InventoryNotificationService {
  InventoryNotificationService._();

  static Future<void> checkAndNotify(List<ProductEntity> products) =>
      InventorySectionNotificationService.checkAndNotify(products);

  static Future<void> notifyNew(
    ProductEntity product, {
    String? createdBy,
  }) =>
      InventorySectionNotificationService.notifyNew(
        product,
        createdBy: createdBy,
      );

  static Future<void> notifyQuantityStatus(ProductEntity product) =>
      InventorySectionNotificationService.notifyQuantityStatus(product);

  static Future<void> notifyOutOfStock(ProductEntity product) =>
      InventorySectionNotificationService.notifyOutOfStock(product);

  static Future<void> notifyLowStock(ProductEntity product) =>
      InventorySectionNotificationService.notifyLowStock(product);

  static Future<void> _sendOrgNotification({
    required String organizationEmail,
    required String title,
    required String body,
    required String type,
    required String actorEmail,
    required Map<String, dynamic> data,
  }) async {
    final isSectionEnabled =
        await SectionNotificationService.isSectionNotificationsEnabled(
          'inventory',
        );
    if (!isSectionEnabled) return;
    final isTypeEnabled =
        await SettingsService.isNotificationTypeEnabled(type);
    if (!isTypeEnabled) return;
    await PushNotificationService.sendOrganizationNotification(
      organizationEmail: organizationEmail,
      title: title,
      body: body,
      type: type,
      actorEmail: actorEmail,
      data: data.map((key, value) => MapEntry(key, value.toString())),
    );
  }

  static Future<void> notifyProductCreated(
    ProductEntity product, {
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: product.organizationEmail,
      title: '📦 إضافة مادة جديدة',
      body:
          'تمت إضافة المادة "${product.name}" بكمية (${product.quantity}) إلى المخزون',
      type: 'inventory_notify_new',
      actorEmail: actorEmail,
      data: {'productId': product.id},
    );
  }

  static Future<void> notifyProductCreatedOrg(
    ProductEntity product, {
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: product.organizationEmail,
      title: '📦 إضافة مادة جديدة',
      body:
          'تمت إضافة المادة "${product.name}" بكمية (${product.quantity}) إلى المخزون',
      type: 'inventory_product_created',
      actorEmail: actorEmail,
      data: {'productId': product.id},
    );
  }

  static Future<void> notifyProductDeletedOrg({
    required String organizationEmail,
    required String productId,
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: organizationEmail,
      title: '🗑️ حذف مادة من المخزون',
      body: 'تم حذف مادة من المخزون',
      type: 'inventory_product_deleted',
      actorEmail: actorEmail,
      data: {'productId': productId},
    );
  }

  static Future<void> notifyProductQuantityUpdated(
    ProductEntity product, {
    required String actorEmail,
  }) async {
    await _sendOrgNotification(
      organizationEmail: product.organizationEmail,
      title: '📦 تحديث كمية مادة',
      body:
          'تم تعديل كمية "${product.name}" إلى (${product.quantity})',
      type: 'inventory_quantity_updated',
      actorEmail: actorEmail,
      data: {'productId': product.id},
    );
  }
}
