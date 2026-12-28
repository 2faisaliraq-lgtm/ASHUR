import 'dart:async';
import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../email/email_normalization_service.dart';
import '../session_service.dart';
import 'push_notification_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
}

class FirebaseNotificationService {
  static const String _fcmTokensField = 'fcmTokens';
  static const String _legacyFcmTokenField = 'fcmToken';
  static const String _webVapidKey = String.fromEnvironment(
    'FIREBASE_WEB_VAPID_KEY',
  );
  static const String _webMessagingServiceWorker = '/firebase-messaging-sw.js';
  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'ashur_notifications',
    'إشعارات أشور',
    description: 'تنبيهات وإشعارات تطبيق أشور',
    importance: Importance.high,
  );

  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  static final EmailNormalizationService _emailService =
      EmailNormalizationService();
  static bool _initialized = false;
  static bool _messagingSupported = false;
  static bool _isSigningOut = false;
  static bool _requiresExplicitRegistration = false;
  static Future<void>? _initializing;
  static Future<void>? _registrationInFlight;
  static Completer<String>? _registrationCompleter;
  static String? _currentInstallationId;
  static StreamSubscription<String>? _registrationSubscription;
  static StreamSubscription<User?>? _authSubscription;
  static StreamSubscription<RemoteMessage>? _foregroundSubscription;
  static StreamSubscription<RemoteMessage>? _openedSubscription;

  static String notificationKeyForType(String type) {
    const aliases = <String, String>{
      'invoice': 'invoice_notify_new',
      'invoice_created': 'invoice_notify_new',
      'invoice_paid': 'invoice_notify_paid',
      'invoice_updated': 'invoice_notify_updated',
      'invoice_deleted': 'invoice_notify_deleted',
      'invoice_cash': 'invoice_notify_cash',
      'invoice_overdue': 'invoice_alert_overdue',
      'invoice_unpaid': 'invoice_alert_unpaid',
      'customer': 'customer_notify_new',
      'customer_created': 'customer_notify_new',
      'customer_updated': 'customer_notify_updated',
      'customer_deleted': 'customer_notify_deleted',
      'customer_zero_balance': 'customer_notify_zero_balance',
      'customer_cash_invoice': 'customer_notify_cash_invoice',
      'customer_credit_limit': 'customer_alert_credit_limit',
      'customer_high_debt': 'customer_alert_high_debt',
      'user': 'user_notify_new',
      'user_created': 'user_notify_new',
      'user_updated': 'user_notify_updated',
      'user_deleted': 'user_notify_deleted',
      'user_status_changed': 'user_notify_status',
      'inventory': 'inventory_notify_new',
      'inventory_product_created': 'inventory_notify_new',
      'inventory_product_deleted': 'inventory_notify_deleted',
      'inventory_quantity_updated': 'inventory_notify_quantity_update',
      'inventory_out_of_stock': 'inventory_alert_out_of_stock',
      'inventory_low_stock': 'inventory_alert_low_stock',
      'subscription': 'subscription_notify_new',
      'subscription_created': 'subscription_notify_new',
      'subscription_updated': 'subscription_notify_updated',
      'subscription_renewed': 'subscription_notify_renewed',
      'subscription_deleted': 'subscription_notify_deleted',
      'subscription_alert_expired': 'subscription_alert_expired',
      'subscription_alert_expiring_soon': 'subscription_alert_expiring_soon',
      'maintenance': 'maintenance_notify_new',
      'maintenance_created': 'maintenance_notify_new',
      'maintenance_updated': 'maintenance_notify_updated',
      'maintenance_deleted': 'maintenance_notify_deleted',
      'maintenance_completed': 'maintenance_notify_completed',
      'maintenance_urgent': 'maintenance_alert_urgent',
      'maintenance_overdue': 'maintenance_alert_overdue',
      'rental': 'rental_notify_new',
      'rental_created': 'rental_notify_new',
      'rental_updated': 'rental_notify_updated',
      'rental_deleted': 'rental_notify_deleted',
      'rental_returned': 'rental_notify_returned',
      'rental_expired': 'rental_alert_expired',
      'rental_expiring_soon': 'rental_alert_expiring_soon',
      'expenses': 'expenses_notify_new',
      'expense_created': 'expenses_notify_new',
      'expense_updated': 'expenses_notify_updated',
      'expense_deleted': 'expenses_notify_deleted',
      'expense_pending': 'expenses_alert_pending',
      'expenses_alert_pending': 'expenses_alert_pending',
      'test_notification': 'enableNotifications',
    };
    return aliases[type] ?? type;
  }

  static Future<void> initialize() async {
    if (_initialized) return;
    final pending = _initializing;
    if (pending != null) return pending;
    final future = _initializeOnce();
    _initializing = future;
    try {
      await future;
    } finally {
      _initializing = null;
    }
  }

  static Future<void> _initializeOnce() async {
    if (!await _messaging.isSupported()) {
      _initialized = true;
      return;
    }
    _messagingSupported = true;
    _registrationSubscription ??= _messaging.onRegistered.listen(
      (installationId) {
        if (installationId.isEmpty) return;
        _currentInstallationId = installationId;
        _requiresExplicitRegistration = false;
        final completer = _registrationCompleter;
        if (completer != null && !completer.isCompleted) {
          completer.complete(installationId);
        }
        if (!_isSigningOut) {
          unawaited(
            registerCurrentUserToken(
              installationId: installationId,
            ).catchError((_) {}),
          );
        }
      },
      onError: (Object error) {
        debugPrint('FCM installation registration stream failed: $error');
      },
    );
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    await _localNotifications.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/launcher_icon'),
        iOS: DarwinInitializationSettings(),
        macOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload == null || payload.isEmpty) return;
        try {
          final decoded = jsonDecode(payload);
          if (decoded is Map) {
            unawaited(
              PushNotificationService.handleNotificationClick(
                Map<String, dynamic>.from(decoded),
              ),
            );
          }
        } on FormatException catch (_) {
          // Ignore malformed local-notification data.
        }
      },
    );
    final androidPlugin = _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidPlugin?.createNotificationChannel(_channel);

    final permission = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    if (permission.authorizationStatus == AuthorizationStatus.authorized ||
        permission.authorizationStatus == AuthorizationStatus.provisional) {
      await _messaging.setForegroundNotificationPresentationOptions(
        alert: false,
        badge: false,
        sound: false,
      );
    }

    _foregroundSubscription ??= FirebaseMessaging.onMessage.listen(
      _showForegroundMessage,
    );
    _openedSubscription ??= FirebaseMessaging.onMessageOpenedApp.listen(
      (message) => unawaited(
        PushNotificationService.handleNotificationClick(_messageData(message)),
      ),
    );
    final initialMessage = await _messaging.getInitialMessage();
    if (initialMessage != null) {
      unawaited(
        PushNotificationService.handleNotificationClick(
          _messageData(initialMessage),
        ),
      );
    }

    _authSubscription ??= FirebaseAuth.instance.authStateChanges().listen((
      user,
    ) {
      if (user == null) return;
      _isSigningOut = false;
      unawaited(registerCurrentUserToken().catchError((_) {}));
    });
    _initialized = true;
    await registerCurrentUserToken();
  }

  static Map<String, dynamic> _messageData(RemoteMessage message) => {
    ...message.data,
    if (message.notification?.title != null)
      'title': message.notification!.title!,
    if (message.notification?.body != null) 'body': message.notification!.body!,
  };

  static Future<void> _showForegroundMessage(RemoteMessage message) async {
    final notification = message.notification;
    final title = notification?.title ?? message.data['title']?.toString();
    final body = notification?.body ?? message.data['body']?.toString();
    if (title == null || body == null) return;
    await _localNotifications.show(
      id: message.messageId?.hashCode ?? DateTime.now().millisecondsSinceEpoch,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'ashur_notifications',
          'إشعارات أشور',
          channelDescription: 'تنبيهات وإشعارات تطبيق أشور',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: jsonEncode(_messageData(message)),
    );
  }

  static Future<String?> getCurrentDeviceRegistrationId() async {
    if (!_initialized) await initialize();
    if (!_messagingSupported) return null;
    if (kIsWeb && _webVapidKey.isEmpty) return null;
    final currentInstallationId = _currentInstallationId;
    if (currentInstallationId != null && currentInstallationId.isNotEmpty) {
      return currentInstallationId;
    }

    final completer = _registrationCompleter ??= Completer<String>();
    try {
      final registrationInFlight = _registrationInFlight;
      if (registrationInFlight != null) {
        await registrationInFlight;
      } else if (kIsWeb || _requiresExplicitRegistration) {
        final registration = _messaging.register(
          vapidKey: kIsWeb ? _webVapidKey : null,
          serviceWorkerScriptPath: kIsWeb ? _webMessagingServiceWorker : null,
        );
        _registrationInFlight = registration;
        try {
          await registration;
        } finally {
          if (identical(_registrationInFlight, registration)) {
            _registrationInFlight = null;
          }
        }
      }
      return await completer.future.timeout(const Duration(seconds: 15));
    } on TimeoutException {
      debugPrint('FCM installation registration timed out');
      return _currentInstallationId;
    } on FirebaseException catch (error) {
      debugPrint(
        'FCM installation registration failed: ${error.code} '
        '${error.message ?? ''}',
      );
      return null;
    } on Exception catch (error) {
      debugPrint('FCM installation registration failed: $error');
      return null;
    } finally {
      if (identical(_registrationCompleter, completer)) {
        _registrationCompleter = null;
      }
    }
  }

  static Future<void> registerCurrentUserToken({String? installationId}) async {
    if (!_initialized) await initialize();
    if (_isSigningOut) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null || user.email == null || user.email!.isEmpty) return;
    final switched = await SessionService.getSwitchedUser();
    final switchedUid = switched?['id']?.toString().trim();
    await registerPlayerIdForUser(
      uid: switchedUid?.isNotEmpty == true ? switchedUid! : user.uid,
      organizationEmail: _emailService.normalize(user.email!),
      installationId: installationId,
    );
  }

  static Future<void> registerPlayerIdForUser({
    required String uid,
    required String organizationEmail,
    String? installationId,
  }) async {
    if (_isSigningOut) return;
    final currentInstallationId =
        installationId ?? await getCurrentDeviceRegistrationId();
    if (currentInstallationId == null ||
        currentInstallationId.isEmpty ||
        _isSigningOut) {
      return;
    }
    await _storeToken(
      uid: uid,
      organizationEmail: organizationEmail,
      token: currentInstallationId,
    );
  }

  static Future<void> _storeToken({
    required String uid,
    required String organizationEmail,
    required String token,
  }) async {
    final users = FirebaseFirestore.instance
        .collection(_emailService.normalize(organizationEmail))
        .doc('users')
        .collection('users');
    final matches = await users
        .where(_fcmTokensField, arrayContains: token)
        .get();
    final legacyMatches = await users
        .where(_legacyFcmTokenField, isEqualTo: token)
        .get();
    final refs = <String, DocumentReference<Map<String, dynamic>>>{
      for (final doc in matches.docs)
        if (doc.id != uid) doc.id: doc.reference,
      for (final doc in legacyMatches.docs)
        if (doc.id != uid) doc.id: doc.reference,
    };
    await FirebaseFirestore.instance.runTransaction((transaction) async {
      final targetRef = users.doc(uid);
      final target = await transaction.get(targetRef);
      final duplicateSnapshots = <DocumentSnapshot<Map<String, dynamic>>>[];
      for (final ref in refs.values) {
        duplicateSnapshots.add(await transaction.get(ref));
      }
      for (final snapshot in duplicateSnapshots) {
        if (!snapshot.exists) continue;
        final data = snapshot.data() ?? const <String, dynamic>{};
        final tokens = (data[_fcmTokensField] as List<dynamic>? ?? const [])
            .whereType<String>()
            .where((value) => value != token)
            .toList();
        transaction.update(snapshot.reference, {
          _fcmTokensField: tokens,
          if (data[_legacyFcmTokenField] == token) _legacyFcmTokenField: null,
        });
      }
      if (target.exists) {
        final data = target.data() ?? const <String, dynamic>{};
        final tokens = <String>{
          ...(data[_fcmTokensField] as List<dynamic>? ?? const [])
              .whereType<String>()
              .where((value) => value.isNotEmpty),
          if (data[_legacyFcmTokenField] is String &&
              (data[_legacyFcmTokenField] as String).isNotEmpty)
            data[_legacyFcmTokenField] as String,
          token,
        };
        transaction.update(targetRef, {
          _fcmTokensField: tokens.toList(),
          _legacyFcmTokenField: token,
        });
      } else {
        transaction.set(targetRef, {
          _fcmTokensField: [token],
          _legacyFcmTokenField: token,
        }, SetOptions(merge: true));
      }
    });
  }

  static Future<String?> getCurrentUserPlayerId(
    String uid, {
    String? organizationEmail,
  }) async {
    final email = organizationEmail ?? FirebaseAuth.instance.currentUser?.email;
    if (email == null || email.isEmpty) return null;
    final snapshot = await FirebaseFirestore.instance
        .collection(_emailService.normalize(email))
        .doc('users')
        .collection('users')
        .doc(uid)
        .get();
    final data = snapshot.data();
    if (data == null) return null;
    final tokens = (data[_fcmTokensField] as List<dynamic>? ?? const [])
        .whereType<String>()
        .where((value) => value.isNotEmpty)
        .toList();
    if (tokens.isNotEmpty) return tokens.first;
    return data[_legacyFcmTokenField] as String?;
  }

  static Future<String?> sendToCurrentDevice({
    required String title,
    required String body,
    required String type,
    required String fcmToken,
    DateTime? scheduledDate,
    int? notificationId,
    Map<String, String>? data,
    String? uid,
    String? organizationEmail,
  }) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return null;
    final switched = await SessionService.getSwitchedUser();
    final effectiveUid = uid ?? switched?['id']?.toString() ?? user.uid;
    final email = _emailService.normalize(
      organizationEmail ?? user.email ?? '',
    );
    if (email.isEmpty || fcmToken.isEmpty) return null;
    final result = await FirebaseFunctions.instance
        .httpsCallable('sendSelfFirebaseNotification')
        .call({
          'title': title,
          'body': body,
          'type': type,
          'notificationKey': notificationKeyForType(type),
          'fcmToken': fcmToken,
          'userId': effectiveUid,
          'notificationId': notificationId,
          'data': data ?? <String, String>{},
          if (scheduledDate != null)
            'sendAfter': scheduledDate.toUtc().toIso8601String(),
        });
    final response = Map<String, dynamic>.from(result.data as Map);
    return response['messageId']?.toString();
  }

  static Future<bool> cancelScheduledNotification(
    String messageId, {
    String? uid,
  }) async {
    try {
      final result = await FirebaseFunctions.instance
          .httpsCallable('cancelSelfFirebaseNotification')
          .call({'scheduleId': messageId, 'userId': ?uid});
      final data = result.data;
      return data is Map && data['canceled'] == true;
    } on Exception catch (error) {
      debugPrint('FCM schedule cancellation failed: $error');
      return false;
    }
  }

  static Future<Map<String, dynamic>> sendOrganizationNotification({
    required String organizationEmail,
    required String title,
    required String body,
    required String type,
    required String actorEmail,
    Map<String, String>? data,
    DateTime? scheduledDate,
    String? currentUserId,
  }) async {
    final normalizedEmail = _emailService.normalize(organizationEmail);
    final switched = await SessionService.getSwitchedUser();
    final switchedUid = switched?['id']?.toString().trim();
    final switchedEmail = switched?['email']?.toString().trim();
    final result = await FirebaseFunctions.instance
        .httpsCallable('sendOrganizationNotification')
        .call({
          'organizationEmail': normalizedEmail,
          'title': title,
          'body': body,
          'type': type,
          'actorEmail':
              switchedUid?.isNotEmpty == true &&
                  switchedEmail?.isNotEmpty == true
              ? switchedEmail
              : actorEmail,
          'actorUid': switchedUid?.isNotEmpty == true
              ? switchedUid
              : currentUserId ?? FirebaseAuth.instance.currentUser?.uid,
          'data': data ?? <String, String>{},
          if (scheduledDate != null)
            'scheduledAt': scheduledDate.toUtc().toIso8601String(),
        });
    final response = result.data;
    return response is Map
        ? Map<String, dynamic>.from(response)
        : <String, dynamic>{'sent': 0};
  }

  static Future<void> unregisterCurrentDevice() async {
    _isSigningOut = true;
    final user = FirebaseAuth.instance.currentUser;
    final installationId = await getCurrentDeviceRegistrationId();
    if (user == null || installationId == null || installationId.isEmpty) {
      await _messaging.unregister();
      _currentInstallationId = null;
      _requiresExplicitRegistration = true;
      return;
    }
    final switched = await SessionService.getSwitchedUser();
    final userIds = <String>{
      user.uid,
      if (switched?['id']?.toString().trim().isNotEmpty == true)
        switched!['id'].toString().trim(),
    };
    final orgEmail = user.email;
    if (orgEmail == null || orgEmail.isEmpty) {
      await _messaging.unregister();
      _currentInstallationId = null;
      _requiresExplicitRegistration = true;
      return;
    }
    final targetUserId = switched?['id']?.toString().trim();
    await FirebaseFunctions.instance
        .httpsCallable('cancelSubscriptionExpirySchedulesForDevice')
        .call({
          'fcmToken': installationId,
          'userId': targetUserId?.isNotEmpty == true ? targetUserId : user.uid,
        });
    final users = FirebaseFirestore.instance
        .collection(_emailService.normalize(orgEmail))
        .doc('users')
        .collection('users');
    for (final uid in userIds) {
      final ref = users.doc(uid);
      final doc = await ref.get();
      if (!doc.exists) continue;
      final data = doc.data() ?? const <String, dynamic>{};
      final tokens = (data[_fcmTokensField] as List<dynamic>? ?? const [])
          .whereType<String>()
          .where((value) => value != installationId)
          .toList();
      await ref.update({
        _fcmTokensField: tokens,
        if (data[_legacyFcmTokenField] == installationId)
          _legacyFcmTokenField: null,
      });
    }
    await _messaging.unregister();
    _currentInstallationId = null;
    _requiresExplicitRegistration = true;
  }

  static Future<void> restoreCurrentUserAfterSignOutFailure() async {
    _isSigningOut = false;
    await registerCurrentUserToken();
  }
}
