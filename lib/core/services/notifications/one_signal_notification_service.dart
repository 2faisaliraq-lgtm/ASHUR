import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:onesignal_flutter/onesignal_flutter.dart';

import '../../email/email_normalization_service.dart';
import '../session_service.dart';
import '../settings_service.dart';

class OneSignalNotificationService {
  static const String _appId = 'e309b00d-2d36-4285-ac55-f7b5831d731d';

  static bool _isInitialized = false;
  static bool _hasSubscriptionObserver = false;
  static Completer<void>? _initCompleter;
  static final EmailNormalizationService _emailService =
      EmailNormalizationService();

  static String _normalizeOrganizationEmail(String email) {
    return _emailService.normalize(email);
  }

  /// ربط نوع الإشعار (type) بالمفتاح المقابل في إعدادات الإشعارات الشخصية
  static String notificationKeyForType(String type) {
    switch (type) {
      // الفواتير
      case 'invoice_notify_new':
      case 'invoice_created':
      case 'invoice':
        return 'invoice_notify_new';
      case 'invoice_notify_paid':
      case 'invoice_paid':
        return 'invoice_notify_paid';
      case 'invoice_notify_updated':
      case 'invoice_updated':
        return 'invoice_notify_updated';
      case 'invoice_notify_deleted':
      case 'invoice_deleted':
        return 'invoice_notify_deleted';
      case 'invoice_notify_cash':
      case 'invoice_cash':
        return 'invoice_notify_cash';
      case 'invoice_alert_overdue':
      case 'invoice_overdue':
        return 'invoice_alert_overdue';
      case 'invoice_alert_unpaid':
      case 'invoice_unpaid':
        return 'invoice_alert_unpaid';

      // العملاء
      case 'customer_notify_new':
      case 'customer_created':
      case 'customer':
        return 'customer_notify_new';
      case 'customer_notify_zero_balance':
        return 'customer_notify_zero_balance';
      case 'customer_notify_updated':
      case 'customer_updated':
        return 'customer_notify_updated';
      case 'customer_notify_deleted':
      case 'customer_deleted':
        return 'customer_notify_deleted';
      case 'customer_notify_cash_invoice':
      case 'customer_cash_invoice':
        return 'customer_notify_cash_invoice';
      case 'customer_zero_balance':
        return 'customer_notify_zero_balance';
      case 'customer_alert_credit_limit':
      case 'customer_credit_limit':
        return 'customer_alert_credit_limit';
      case 'customer_alert_high_debt':
      case 'customer_high_debt':
        return 'customer_alert_high_debt';

      // المخزون
      case 'inventory_notify_new':
      case 'inventory_product_created':
      case 'inventory':
        return 'inventory_notify_new';
      case 'inventory_notify_deleted':
      case 'inventory_product_deleted':
        return 'inventory_notify_deleted';
      case 'inventory_notify_quantity_update':
      case 'inventory_quantity_updated':
        return 'inventory_notify_quantity_update';
      case 'inventory_alert_out_of_stock':
      case 'inventory_out_of_stock':
        return 'inventory_alert_out_of_stock';
      case 'inventory_alert_low_stock':
      case 'inventory_low_stock':
        return 'inventory_alert_low_stock';

      // الاشتراكات
      case 'subscription_notify_new':
      case 'subscription_created':
      case 'subscription':
        return 'subscription_notify_new';
      case 'subscription_notify_updated':
      case 'subscription_updated':
        return 'subscription_notify_updated';
      case 'subscription_notify_renewed':
      case 'subscription_renewed':
        return 'subscription_notify_renewed';
      case 'subscription_notify_deleted':
      case 'subscription_deleted':
        return 'subscription_notify_deleted';
      case 'subscription_alert_expired':
        return 'subscription_alert_expired';
      case 'subscription_alert_expiring_soon':
        return 'subscription_alert_expiring_soon';

      // الصيانة
      case 'maintenance_notify_new':
      case 'maintenance_created':
      case 'maintenance':
        return 'maintenance_notify_new';
      case 'maintenance_notify_updated':
      case 'maintenance_updated':
        return 'maintenance_notify_updated';
      case 'maintenance_notify_deleted':
      case 'maintenance_deleted':
        return 'maintenance_notify_deleted';
      case 'maintenance_notify_completed':
      case 'maintenance_completed':
        return 'maintenance_notify_completed';
      case 'maintenance_alert_urgent':
      case 'maintenance_urgent':
        return 'maintenance_alert_urgent';
      case 'maintenance_alert_overdue':
      case 'maintenance_overdue':
        return 'maintenance_alert_overdue';

      // التأجير
      case 'rental_notify_new':
      case 'rental_created':
      case 'rental':
        return 'rental_notify_new';
      case 'rental_notify_updated':
      case 'rental_updated':
        return 'rental_notify_updated';
      case 'rental_notify_deleted':
      case 'rental_deleted':
        return 'rental_notify_deleted';
      case 'rental_notify_returned':
      case 'rental_returned':
        return 'rental_notify_returned';
      case 'rental_alert_expired':
      case 'rental_expired':
        return 'rental_alert_expired';
      case 'rental_alert_expiring_soon':
      case 'rental_expiring_soon':
        return 'rental_alert_expiring_soon';

      // المصروفات
      case 'expenses_notify_new':
      case 'expense_created':
      case 'expenses':
        return 'expenses_notify_new';
      case 'expenses_notify_updated':
      case 'expense_updated':
        return 'expenses_notify_updated';
      case 'expenses_notify_deleted':
      case 'expense_deleted':
        return 'expenses_notify_deleted';
      case 'expense_pending':
      case 'expenses_alert_pending':
        return 'expenses_alert_pending';

      // اختبار
      case 'test_notification':
        return 'enableNotifications';

      // افتراضي: استخدام النوع نفسه كمفتاح
      default:
        return type;
    }
  }

  static Future<void> initialize() async {
    if (_isInitialized) return;
    if (_initCompleter != null) return _initCompleter!.future;

    final completer = Completer<void>();
    _initCompleter = completer;

    try {
      await OneSignal.initialize(_appId);
      await OneSignal.Notifications.requestPermission(true);
      OneSignal.Notifications.addForegroundWillDisplayListener((event) {
        event.notification.display();
      });
      OneSignal.Notifications.addClickListener((event) {
        final notification = event.notification;
        final additionalData = notification.additionalData;
        if (additionalData != null) {
          final type = additionalData['type'] as String?;
          final title = additionalData['title'] as String?;
          final body = additionalData['body'] as String?;
          // يمكن التوسع هنا لتوجيه المستخدم إلى الشاشة ذات العلاقة حسب النوع
          // مثال: إذا كان type يحتوي على invoice_id، توجيه إلى شاشة الفاتورة
          debugPrint(
            'OneSignal notification clicked: type=$type, title=$title, body=$body',
          );
        }
      });
      if (!_hasSubscriptionObserver) {
        OneSignal.User.pushSubscription.addObserver((stateChanges) {
          final playerId = stateChanges.current.id;
          if (FirebaseAuth.instance.currentUser != null &&
              playerId != null &&
              playerId.isNotEmpty) {
            unawaited(
              _registerWithRetry(
                () => registerCurrentUserPlayerId(),
              ).catchError((Object _) {}),
            );
          }
        });
        _hasSubscriptionObserver = true;
      }
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await OneSignal.login(user.uid);
        await _registerWithRetry(() => registerCurrentUserPlayerId());
      }
      _isInitialized = true;
      completer.complete();

      FirebaseAuth.instance.authStateChanges().listen((user) async {
        if (user == null) {
          await OneSignal.logout();
          return;
        }
        unawaited(() async {
          try {
            await OneSignal.login(user.uid);
            await _registerWithRetry(() => registerCurrentUserPlayerId());
          } on Exception catch (_) {
            // إعادة التسجيل تحاول مجدداً عند تغير حالة المصادقة.
          }
        }());
      });
    } on Exception catch (e) {
      final message = e.toString();
      if (message.contains('session_time')) {
        _isInitialized = false;
        completer.complete();
        _initCompleter = null;
      } else {
        completer.completeError(e);
        _initCompleter = null;
      }
    }

    return completer.future;
  }

  static Future<void> sendOrganizationNotification({
    required String organizationEmail,
    required String title,
    required String body,
    required String type,
    required String actorEmail,
    Map<String, String>? data,
    DateTime? scheduledDate,
    bool ignoreUserSettings = false,
    bool respectUserSettings = true,
    String? currentUserId,
  }) async {
    final normalizedEmail = _normalizeOrganizationEmail(organizationEmail);
    final switchedUser = await SessionService.getSwitchedUser();
    final switchedUid = switchedUser?['id']?.toString();
    final callable = FirebaseFunctions.instance.httpsCallable(
      'sendOrganizationNotification',
    );
    try {
      await callable.call({
        'organizationEmail': normalizedEmail,
        'title': title,
        'body': body,
        'type': type,
        'actorEmail': actorEmail,
        'respectUserSettings': respectUserSettings && !ignoreUserSettings,
        'actorUid':
            currentUserId ??
            (switchedUid?.isNotEmpty == true
                ? switchedUid
                : FirebaseAuth.instance.currentUser?.uid),
        'data': data ?? <String, String>{},
        if (scheduledDate != null)
          'scheduledAt': scheduledDate.toUtc().toIso8601String(),
      });
    } on Exception catch (e) {
      debugPrint('sendOrganizationNotification failed: $e');
    }
  }

  static Future<String?> getCurrentUserPlayerId(
    String uid, {
    String? organizationEmail,
  }) async {
    return _getCurrentUserPlayerId(uid, organizationEmail: organizationEmail);
  }

  static Future<String?> sendToCurrentDevice({
    required String title,
    required String body,
    required String type,
    required String subscriptionId,
    DateTime? scheduledDate,
    int? notificationId,
    String? uid,
    String? organizationEmail,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;

    final switchedUser = uid == null || organizationEmail == null
        ? await SessionService.getSwitchedUser()
        : null;
    final switchedUid = switchedUser?['id']?.toString();
    final effectiveUid =
        uid ?? (switchedUid?.isNotEmpty == true ? switchedUid! : user.uid);
    final effectiveOrganizationEmail =
        organizationEmail ?? switchedUser?['email']?.toString() ?? user.email;
    if (effectiveOrganizationEmail == null ||
        effectiveOrganizationEmail.isEmpty) {
      return null;
    }
    final normalizedEmail = _normalizeOrganizationEmail(
      effectiveOrganizationEmail,
    );

    // جلب اشتراك الجهاز المسجل للمستخدم الفعلي.
    final userDoc = await FirebaseFirestore.instance
        .collection(normalizedEmail)
        .doc('users')
        .collection('users')
        .doc(effectiveUid)
        .get();

    final userData = userDoc.data();
    final playerId =
        userData?['oneSignalPlayerId'] as String? ??
        (userData?['oneSignalPlayerIds'] as List<dynamic>?)
            ?.whereType<String>()
            .firstWhere((id) => id.isNotEmpty, orElse: () => '');
    if (playerId == null || playerId.isEmpty) {
      return null;
    }

    // ⚠️ فحص إعدادات الإشعارات الشخصية للمستخدم الحالي قبل الإرسال
    // ⚠️ الإشعارات الشخصية معطلة افتراضياً؛ يمكّن المستخدم ما يحتاجه بنفسه.
    final typeKey = notificationKeyForType(type);
    final currentSettings = await SettingsService.getUserNotificationSettings(
      effectiveUid,
      organizationEmail: normalizedEmail,
    );
    final notificationsEnabled =
        currentSettings['enableNotifications'] as bool? ?? false;
    final pushEnabled =
        currentSettings['enablePushNotifications'] as bool? ?? false;
    if (!notificationsEnabled || !pushEnabled) {
      return null;
    }
    if (typeKey != 'enableNotifications' &&
        (currentSettings[typeKey] as bool? ?? false) == false) {
      return null;
    }

    try {
      final result = await FirebaseFunctions.instance
          .httpsCallable('sendSelfOneSignalNotification')
          .call({
            'title': title,
            'body': body,
            'type': type,
            'notificationKey': typeKey,
            'subscriptionId': playerId,
            'notificationId': notificationId,
            if (scheduledDate != null)
              'sendAfter': scheduledDate.toUtc().toIso8601String(),
          });
      final responseData = Map<String, dynamic>.from(result.data as Map);
      return responseData['messageId']?.toString();
    } on FirebaseFunctionsException catch (e) {
      debugPrint('sendSelfOneSignalNotification failed: $e');
      return null;
    }
  }

  static Future<void> cancelScheduledNotification(String messageId) async {
    try {
      await FirebaseFunctions.instance
          .httpsCallable('cancelSelfOneSignalNotification')
          .call({'messageId': messageId});
    } on Exception catch (e) {
      debugPrint('cancelSelfOneSignalNotification failed: $e');
    }
  }

  static Future<String?> getUserPlayerIdByEmail(
    String organizationEmail,
    String email,
  ) async {
    return _getUserPlayerIdByEmail(organizationEmail, email);
  }

  static Future<String?> _getCurrentUserPlayerId(
    String uid, {
    String? organizationEmail,
  }) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      final email = organizationEmail ?? user?.email;
      if (email == null) return null;

      final normalizedEmail = _normalizeOrganizationEmail(email);
      final doc = await FirebaseFirestore.instance
          .collection(normalizedEmail)
          .doc('users')
          .collection('users')
          .doc(uid)
          .get();

      final data = doc.data();
      if (data == null) return null;
      final playerId = data['oneSignalPlayerId'] as String?;
      if (playerId != null && playerId.isNotEmpty) return playerId;
      final playerIds = data['oneSignalPlayerIds'] as List<dynamic>?;
      return playerIds?.whereType<String>().firstWhere(
        (id) => id.isNotEmpty,
        orElse: () => '',
      );
    } on Exception catch (_) {
      return null;
    }
  }

  static Future<String?> _getUserPlayerIdByEmail(
    String organizationEmail,
    String email,
  ) async {
    try {
      final normalizedEmail = _normalizeOrganizationEmail(organizationEmail);
      final doc = await FirebaseFirestore.instance
          .collection(normalizedEmail)
          .doc('users')
          .collection('users')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (doc.docs.isEmpty) return null;
      final data = doc.docs.first.data();
      return data['oneSignalPlayerId'] as String?;
    } on Exception catch (_) {
      return null;
    }
  }

  static Future<void> registerPlayerIdForUser({
    required String uid,
    required String organizationEmail,
  }) async {
    // اشتراك OneSignal مرتبط بالمستخدم الفعلي المارر (الموظف بعد التبديل).
    // لا نستخدم FirebaseAuth.instance.currentUser لأن التبديل يتم عبر المدير
    // ويبقى المستخدم المصادّق هو المدير بدلاً من المستخدم الفعلي.
    await _registerWithRetry(
      () => _doRegisterPlayerIdForUser(
        uid: uid,
        organizationEmail: organizationEmail,
      ),
    );
  }

  static Future<void> registerCurrentUserPlayerId() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    // التحقق من وجود مستخدم مبدل (الموظف الفعلي بعد التبديل من المدير)
    // FirebaseAuth.instance.currentUser يظل المدير، لكن المستخدم الفعلي قد يكون موظفاً مبدلاً إليه
    final switchedUser = await SessionService.getSwitchedUser();
    final switchedUserId = switchedUser?['id']?.toString();
    final switchedUserEmail = switchedUser?['email']?.toString();

    // استخدام معرف المستخدم المبدل إذا وجد، وإلا استخدام المستخدم المصادّق حالياً
    final effectiveUid = switchedUserId?.isNotEmpty == true
        ? switchedUserId!
        : user.uid;
    final effectiveEmail = switchedUserEmail?.isNotEmpty == true
        ? switchedUserEmail!
        : user.email;

    if (effectiveEmail == null || effectiveEmail.isEmpty) return;

    await _registerWithRetry(
      () => _doRegisterCurrentUserPlayerId(
        user: user,
        effectiveUid: effectiveUid,
        effectiveEmail: effectiveEmail,
      ),
    );
  }

  static Future<void> _doRegisterPlayerIdForUser({
    required String uid,
    required String organizationEmail,
  }) async {
    final playerId = await _waitForPlayerId();
    if (playerId == null) return;

    await _storePlayerId(
      uid: uid,
      organizationEmail: organizationEmail,
      playerId: playerId,
    );
  }

  static Future<void> _doRegisterCurrentUserPlayerId({
    required User user,
    String? playerId,
    String? effectiveUid,
    String? effectiveEmail,
  }) async {
    final currentPlayerId = playerId ?? await _waitForPlayerId();
    if (currentPlayerId == null) return;

    final uid = effectiveUid ?? user.uid;
    final organizationEmail = effectiveEmail ?? user.email;
    if (organizationEmail == null || organizationEmail.isEmpty) return;

    await _storePlayerId(
      uid: uid,
      organizationEmail: organizationEmail,
      playerId: currentPlayerId,
    );
  }

  static Future<String?> _waitForPlayerId() async {
    for (var attempt = 0; attempt < 10; attempt++) {
      final playerId = OneSignal.User.pushSubscription.id;
      if (playerId != null && playerId.isNotEmpty) return playerId;
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    return null;
  }

  static Future<void> _storePlayerId({
    required String uid,
    required String organizationEmail,
    required String playerId,
  }) async {
    final normalizedEmail = _normalizeOrganizationEmail(organizationEmail);
    final usersRef = FirebaseFirestore.instance
        .collection(normalizedEmail)
        .doc('users')
        .collection('users');

    // ✅ استخدام معاملة لضمان الذرية عند تحديث معرف اللاعب
    await FirebaseFirestore.instance.runTransaction((transaction) async {
      // إزالة هذا playerId من جميع المستخدمين الآخرين في المؤسسة
      final arrayDocs = await usersRef
          .where('oneSignalPlayerIds', arrayContains: playerId)
          .get();
      for (final doc in arrayDocs.docs) {
        if (doc.id == uid) continue;
        final data = doc.data();
        final existingArray =
            (data['oneSignalPlayerIds'] as List<dynamic>?)
                ?.where((e) => e is String && e != playerId)
                .toList() ??
            [];
        final existingSingle = data['oneSignalPlayerId'] as String?;
        final newSingle = existingSingle == playerId
            ? (existingArray.isNotEmpty ? existingArray.first : null)
            : existingSingle;
        transaction.update(doc.reference, {
          'oneSignalPlayerId': newSingle,
          'oneSignalPlayerIds': existingArray,
        });
      }

      // إزالة من الحقل المفرد oneSignalPlayerId (إذا لم يكن موجوداً في المصفوفة)
      final singleDocs = await usersRef
          .where('oneSignalPlayerId', isEqualTo: playerId)
          .get();
      for (final doc in singleDocs.docs) {
        if (doc.id == uid) continue;
        transaction.update(doc.reference, {
          'oneSignalPlayerId': null,
          'oneSignalPlayerIds': FieldValue.arrayRemove([playerId]),
        });
      }

      // تحديث أو إنشاء مستند المستخدم الحالي
      final docRef = usersRef.doc(uid);
      final docSnapshot = await transaction.get(docRef);

      if (docSnapshot.exists) {
        final existingData = docSnapshot.data() ?? {};
        final existingSingle = existingData['oneSignalPlayerId'] as String?;
        final existingArray =
            existingData['oneSignalPlayerIds'] as List<dynamic>?;

        final mergedIds = <String>{};
        if (existingSingle != null && existingSingle.isNotEmpty) {
          mergedIds.add(existingSingle);
        }
        if (existingArray != null) {
          for (final id in existingArray) {
            if (id is String && id.isNotEmpty) {
              mergedIds.add(id);
            }
          }
        }
        mergedIds.add(playerId);

        final firstId = mergedIds.isNotEmpty ? mergedIds.first : playerId;
        final allIds = mergedIds.toList();

        transaction.update(docRef, {
          'oneSignalPlayerId': firstId,
          'oneSignalPlayerIds': allIds,
        });
      } else {
        transaction.set(docRef, {
          'oneSignalPlayerId': playerId,
          'oneSignalPlayerIds': [playerId],
        }, SetOptions(merge: true));
      }
    });
  }

  static Future<void> _registerWithRetry(
    Future<void> Function() operation,
  ) async {
    const maxAttempts = 3;
    const baseDelayMs = 500;

    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        await operation();
        return;
      } on Exception catch (_) {
        if (attempt == maxAttempts) rethrow;
        await Future.delayed(Duration(milliseconds: baseDelayMs * attempt));
      }
    }
  }
}
