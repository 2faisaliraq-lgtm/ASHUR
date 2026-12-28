import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../../core/widgets/loading_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_it/get_it.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import '../../app/config/app_initializer.dart';
import '../../core/middleware/admin_check_middleware.dart';
import '../../core/navigation/main_navigation_page.dart';
import '../../core/navigation/navigation_service.dart';
import '../../core/permissions/permission_checker.dart';
import '../../core/services/auth_navigation_service.dart';
import '../../core/services/notifications/firebase_notification_service.dart';
import '../../core/services/notifications/push_notification_service.dart';
import '../../core/services/session_service.dart';
import '../../core/services/enabled_modules_service.dart';
import '../../core/theme/assyrian_theme.dart';
import '../../features/auth/domain/entities/user_entity.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/pages/create_admin_page.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/role_access_code_page.dart';
import '../../features/users/presentation/bloc/users_bloc.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  // حالة التحقق
  bool _isChecking = true;
  bool _isSendingVerificationEmail = false;
  bool _verificationEmailSent = false;
  String _loadingText = 'جاري التحميل...';
  Widget? _nextScreen;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.6, curve: Curves.easeIn),
      ),
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0, 0.8, curve: Curves.elasticOut),
      ),
    );

    _controller.forward();

    // بدء جميع عمليات التحقق
    _performAllChecks();
  }

  /// إجراء جميع عمليات التحقق المطلوبة بسرعة فائقة مع إعادة محاولة تلقائية
  Future<void> _performAllChecks() async {
    final startTime = DateTime.now();
    const minDisplayDuration = Duration(milliseconds: 200);
    const maxRetries = 3;

    // التحقق من الاتصال بالإنترنت أولاً
    final hasInternet = await _checkInternetAccess();
    if (!hasInternet) {
      if (mounted) {
        setState(() {
          _isChecking = false;
          _nextScreen = _buildCheckErrorScreen(
            title: 'لا يوجد اتصال بالخادم',
            message:
                'لا يوجد اتصال بالإنترنت.\nيرجى التحقق من الاتصال والمحاولة مرة أخرى.',
          );
        });
      }
      return;
    }

    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      if (mounted) {
        setState(() {
          _loadingText = attempt > 1
              ? 'جاري إعادة المحاولة... ($attempt/$maxRetries)'
              : 'جاري التحقق من المصادقة...';
        });
      }

      final nextScreen = await _attemptChecks(startTime, minDisplayDuration);
      if (nextScreen != null) {
        if (mounted) {
          setState(() {
            _isChecking = false;
            _nextScreen = nextScreen;
          });
          if (nextScreen is MainNavigationPage) {
            PushNotificationService.setNavigationReady(true);
          }
        }
        return;
      }

      if (attempt < maxRetries) {
        await Future.delayed(const Duration(seconds: 1));
      }
    }

    if (mounted) {
      setState(() {
        _isChecking = false;
        _nextScreen = _buildCheckErrorScreen(
          title: 'تعذر تحميل بيانات المؤسسة',
          message:
              'تعذر قراءة بيانات المؤسسة بعد عدة محاولات. إذا ظهر '
              'PERMISSION_DENIED، تحقق من تطابق بريد الحساب مع المؤسسة '
              'ومن قواعد Firestore المنشورة على المشروع، ثم أعد المحاولة.',
        );
      });
    }
  }

  Future<bool> _checkInternetAccess() async {
    try {
      final results = await Connectivity().checkConnectivity();
      final result = results.isNotEmpty
          ? results.first
          : ConnectivityResult.none;

      if (result == ConnectivityResult.none) {
        return false;
      }

      if (kIsWeb) {
        return true;
      }

      final lookupResult = await InternetAddress.lookup('google.com');
      return lookupResult.isNotEmpty && lookupResult[0].rawAddress.isNotEmpty;
    } on Object catch (_) {
      return false;
    }
  }

  Future<Widget?> _attemptChecks(
    DateTime startTime,
    Duration minDisplayDuration,
  ) async {
    try {
      await AppInitializer.ensureInitialized();

      if (mounted) {
        setState(() {
          _loadingText = 'جاري التحقق من المصادقة...';
        });
      }

      final authStateChanges = FirebaseAuth.instance.authStateChanges();

      final user = await authStateChanges
          .firstWhere(
            (user) => user != null,
            orElse: () => FirebaseAuth.instance.currentUser,
          )
          .timeout(
            const Duration(seconds: 1, milliseconds: 500),
            onTimeout: () => FirebaseAuth.instance.currentUser,
          );

      if (user == null) {
        await _waitForMinTime(startTime, minDisplayDuration);
        return const LoginPage();
      }

      // Refresh the authenticated user's claims before checking owner-only
      // Firestore rules. A stale ID token can otherwise fail the splash check.
      await user.reload();
      final refreshedUser = FirebaseAuth.instance.currentUser;
      if (refreshedUser == null) {
        await _waitForMinTime(startTime, minDisplayDuration);
        return const LoginPage();
      }
      await refreshedUser.getIdToken(true);
      final usesEmailPassword = refreshedUser.providerData.any(
        (provider) => provider.providerId == 'password',
      );
      if (usesEmailPassword && !refreshedUser.emailVerified) {
        return _buildCheckErrorScreen(
          title: 'تحديث مهم: توثيق الحساب',
          message:
              'يتطلب هذا الحساب تأكيد ملكية البريد الإلكتروني قبل المتابعة.',
          canSendEmailVerification: true,
        );
      }

      // ⚠️ تسجيل Player ID في الخلفية (غير حاجب):
      // استدعاء شبكي (استعلام + batch في Firestore) كان
      // يُنتظر في المسار الحرج فيؤخر التوجيه ويسبب تجمد
      // البدء. التسجيل غير ضروري للتوجيه ومسجّل أيضاً
      // عبر مستمع authStateChanges داخل Firebase Messaging.
      unawaited(
        FirebaseNotificationService.registerCurrentUserToken().catchError(
          (Object _) {},
        ),
      );

      final userEntity = UserEntity(
        id: refreshedUser.uid,
        email: refreshedUser.email ?? '',
        name: refreshedUser.displayName,
        phoneNumber: refreshedUser.phoneNumber,
        photoUrl: refreshedUser.photoURL,
        provider: refreshedUser.providerData.isEmpty
            ? null
            : refreshedUser.providerData.first.providerId,
        createdAt: refreshedUser.metadata.creationTime ?? DateTime.now(),
        lastLoginAt: refreshedUser.metadata.lastSignInTime,
      );

      if (mounted) {
        setState(() {
          _loadingText = 'جاري تجهيز التطبيق...';
        });
      }

      final hasAdmin = await AdminCheckMiddleware.checkAdminWithDetails()
          .timeout(
            const Duration(milliseconds: 1200),
            onTimeout: () => const AdminCheckResult(
              hasAdmin: false,
              hasAnyUsers: false,
              usersCount: 0,
              adminsCount: 0,
              recommendedRoute: '/create-admin',
              checkFailed: true,
            ),
          );

      if (hasAdmin.checkFailed || !hasAdmin.hasAdmin) {
        await _waitForMinTime(startTime, minDisplayDuration);
        return null;
      }

      // ⚠️ مهلة 15 ثانية (لا 1.2s): checkAuthNavigation
      // يجري عدة استعلامات Firestore (مدير + دور
      // المستخدم + الأدوار) ولكل منها مهلة 10s
      // داخلياً، فمهلة 1.2s كانت تنقطع قبل اكتمالها
      // فتتجاهل شاشة رمز الوصول وتذهب للداشبورد.
      // وعند انتهاء المهلة الافتراضي شاشة رمز الوصول
      // (آمن) لا الداشبورد — لا تمنح الدخول دون تحقق.
      final result = await AuthNavigationService.checkAuthNavigation(userEntity)
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () => AuthNavigationResult.needsAccessCode(userEntity),
          );

      await _waitForMinTime(startTime, minDisplayDuration);

      switch (result.type) {
        case AuthNavigationType.needsAdminSetup:
          return BlocProvider<UsersBloc>(
            create: (context) => GetIt.instance<UsersBloc>(),
            child: const CreateAdminPage(),
          );
        case AuthNavigationType.needsAccessCode:
          return RoleAccessCodePage(
            userEmail: result.user?.email ?? userEntity.email,
            userName: result.user?.name ?? userEntity.name ?? '',
          );
        case AuthNavigationType.navigateToMain:
          // تحميل مسبق للبيانات في شاشة السبلش لتسريع opening MainNavigationPage
          await _preloadNavigationData(userEntity);
          await _waitForMinTime(startTime, minDisplayDuration);
          return const MainNavigationPage();
        case AuthNavigationType.error:
          return _buildCheckErrorScreen(
            title: 'تعذر إتمام العملية',
            message:
                result.errorMessage ??
                'حدث خطأ أثناء التحقق من الحالة.\nيرجى المحاولة مرة أخرى.',
          );
      }
    } on Exception catch (_) {
      await _waitForMinTime(startTime, minDisplayDuration);
      return null;
    }
  }

  /// الانتظار للحد الأدنى من وقت العرض
  Future<void> _waitForMinTime(DateTime startTime, Duration minDuration) async {
    final elapsed = DateTime.now().difference(startTime);
    if (elapsed < minDuration) {
      await Future.delayed(minDuration - elapsed);
    }
  }

  /// تحميل مسبق للبيانات في شاشة السبلش لتسريع opening MainNavigationPage
  Future<void> _preloadNavigationData(UserEntity userEntity) async {
    try {
      final permissionChecker = PermissionChecker();
      await permissionChecker.initialize();

      // تحميل مسبق للصلاحيات
      final permissions = await permissionChecker.getUserPermissions();

      // تحميل مسبق لبيانات المستخدم المبدل
      final navigationService = NavigationService();
      final hasSwitchedUser = await SessionService.hasSwitchedUser();
      Map<String, dynamic>? switchedUserData;
      if (hasSwitchedUser) {
        switchedUserData = await SessionService.getSwitchedUser();
      }
      navigationService.switchedUser.value = switchedUserData;

      // تحميل مسبق لعناصر التنقل مع الصلاحيات
      final isAdmin =
          permissions.contains('admin') ||
          permissions.contains('ADMIN') ||
          permissions.contains('users_manage');
      await navigationService.initializeNavigation(
        userPermissions: permissions,
        isAdmin: isAdmin,
      );

      // تحميل مسبق لوحدات النظام المفعلة
      final enabledModules = await EnabledModulesService().getEnabledModules();
      navigationService.enabledModulesNotifier.value = enabledModules;

      // تحميل مسبق لإعدادات الإجراءات السريعة من SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      final savedActions = prefs.getString('dashboard_quick_actions');
      final quickActionsSettings = <String, bool>{};
      if (savedActions != null) {
        try {
          final List<dynamic> decoded = jsonDecode(savedActions);
          for (var item in decoded) {
            if (item is Map<String, dynamic>) {
              final id = item['id'];
              final enabled = item['enabled'];
              if (id is String && enabled is bool) {
                quickActionsSettings[id] = enabled;
              }
            }
          }
        } on Exception catch (_) {
          // إذا كانت البيانات تالفة، نستخدم الإعدادات الافتراضية
        }
      }
      navigationService.quickActionsSettings.value = quickActionsSettings;
    } on Exception catch (_) {
      // في حالة الخطأ، سيتم التحميل العادي عند opening MainNavigationPage
    }
  }

  /// بناء شاشة خطأ التحقق من النظام
  Widget _buildCheckErrorScreen({
    required String title,
    required String message,
    bool canSendEmailVerification = false,
  }) {
    final email = FirebaseAuth.instance.currentUser?.email?.trim();

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: AssyrianTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight > 48.h
                        ? constraints.maxHeight - 48.h
                        : 0,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: AssyrianTheme.assyrianCard(
                        margin: EdgeInsets.zero,
                        padding: EdgeInsets.all(24.w),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 68.w,
                              height: 68.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: AssyrianTheme.primaryGradient,
                                boxShadow: AssyrianTheme.assyrianShadow,
                              ),
                              child: Icon(
                                canSendEmailVerification
                                    ? Icons.mark_email_read_outlined
                                    : Icons.warning_amber_rounded,
                                size: 34.sp,
                                color: AssyrianTheme.deepBlue,
                              ),
                            ),
                            SizedBox(height: 20.h),
                            Text(
                              title,
                              style: AssyrianTheme.titleStyle.copyWith(
                                fontSize: 23.sp,
                                color: AssyrianTheme.deepBlue,
                                height: 1.35,
                                shadows: const [],
                              ),
                              textAlign: TextAlign.center,
                            ),
                            SizedBox(height: 12.h),
                            Text(
                              message,
                              style: AssyrianTheme.bodyStyle.copyWith(
                                fontSize: 15.sp,
                                height: 1.7,
                                color: AssyrianTheme.textSecondary,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            if (canSendEmailVerification) ...[
                              SizedBox(height: 20.h),
                              if (email != null && email.isNotEmpty)
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 16.w,
                                    vertical: 13.h,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AssyrianTheme.deepBlue.withValues(
                                      alpha: 0.05,
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: AssyrianTheme.primaryGold
                                          .withValues(alpha: 0.35),
                                    ),
                                  ),
                                  child: Column(
                                    children: [
                                      Text(
                                        'سيُرسل الرابط إلى',
                                        style: AssyrianTheme.bodyStyle.copyWith(
                                          fontSize: 13.sp,
                                          color: AssyrianTheme.textSecondary,
                                        ),
                                      ),
                                      SizedBox(height: 4.h),
                                      Directionality(
                                        textDirection: TextDirection.ltr,
                                        child: Text(
                                          email,
                                          style: AssyrianTheme.bodyStyle
                                              .copyWith(
                                                fontSize: 15.sp,
                                                fontWeight: FontWeight.w700,
                                              ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              SizedBox(height: 18.h),
                              _buildVerificationStep(
                                number: '١',
                                text: 'افتح رسالة التحقق في بريدك الإلكتروني.',
                              ),
                              SizedBox(height: 8.h),
                              _buildVerificationStep(
                                number: '٢',
                                text: 'اضغط رابط توثيق البريد من آشور.',
                              ),
                              SizedBox(height: 8.h),
                              _buildVerificationStep(
                                number: '٣',
                                text: 'ارجع إلى التطبيق واضغط «إعادة التحقق».',
                              ),
                              if (_verificationEmailSent) ...[
                                SizedBox(height: 16.h),
                                Container(
                                  width: double.infinity,
                                  padding: EdgeInsets.all(12.w),
                                  decoration: BoxDecoration(
                                    color: AssyrianTheme.success.withValues(
                                      alpha: 0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    'أُرسل الرابط. إذا لم يظهر خلال دقائق، افحص مجلد الرسائل غير المرغوب فيها.',
                                    style: AssyrianTheme.bodyStyle.copyWith(
                                      fontSize: 13.sp,
                                      height: 1.5,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                              SizedBox(height: 22.h),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton.icon(
                                  onPressed: _isSendingVerificationEmail
                                      ? null
                                      : _sendEmailVerificationLink,
                                  icon: _isSendingVerificationEmail
                                      ? SizedBox(
                                          width: 18.w,
                                          height: 18.w,
                                          child:
                                              const CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                        )
                                      : const Icon(
                                          Icons.mark_email_read_outlined,
                                        ),
                                  label: Text(
                                    _isSendingVerificationEmail
                                        ? 'جارٍ إرسال الرابط...'
                                        : _verificationEmailSent
                                        ? 'إعادة إرسال رابط التوثيق'
                                        : 'إرسال رابط التوثيق',
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AssyrianTheme.primaryGold,
                                    foregroundColor: AssyrianTheme.deepBlue,
                                    disabledBackgroundColor: AssyrianTheme
                                        .primaryGold
                                        .withValues(alpha: 0.55),
                                    padding: EdgeInsets.symmetric(
                                      vertical: 15.h,
                                    ),
                                    textStyle: TextStyle(
                                      fontFamily: 'Cairo',
                                      fontSize: 15.sp,
                                      fontWeight: FontWeight.w700,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                            SizedBox(
                              height: canSendEmailVerification ? 10.h : 24.h,
                            ),
                            SizedBox(
                              width: double.infinity,
                              child: canSendEmailVerification
                                  ? OutlinedButton.icon(
                                      onPressed: _isChecking
                                          ? null
                                          : () => _retryChecks(),
                                      icon: const Icon(Icons.refresh_rounded),
                                      label: const Text('إعادة التحقق'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AssyrianTheme.deepBlue,
                                        side: const BorderSide(
                                          color: AssyrianTheme.primaryGold,
                                          width: 1.5,
                                        ),
                                        padding: EdgeInsets.symmetric(
                                          vertical: 14.h,
                                        ),
                                      ),
                                    )
                                  : ElevatedButton.icon(
                                      onPressed: _retryChecks,
                                      icon: const Icon(Icons.refresh_rounded),
                                      label: const Text('إعادة المحاولة'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            AssyrianTheme.primaryGold,
                                        foregroundColor: AssyrianTheme.deepBlue,
                                        padding: EdgeInsets.symmetric(
                                          vertical: 14.h,
                                        ),
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildVerificationStep({
    required String number,
    required String text,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 25.w,
          height: 25.w,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: AssyrianTheme.primaryGold.withValues(alpha: 0.18),
            shape: BoxShape.circle,
          ),
          child: Text(
            number,
            style: AssyrianTheme.bodyStyle.copyWith(
              fontSize: 13.sp,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        SizedBox(width: 10.w),
        Expanded(
          child: Padding(
            padding: EdgeInsets.only(top: 2.h),
            child: Text(
              text,
              style: AssyrianTheme.bodyStyle.copyWith(
                fontSize: 13.sp,
                height: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _retryChecks() {
    setState(() {
      _isChecking = true;
      _nextScreen = null;
    });
    _performAllChecks();
  }

  void _refreshEmailVerificationScreen() {
    if (FirebaseAuth.instance.currentUser?.emailVerified != false) return;
    _nextScreen = _buildCheckErrorScreen(
      title: 'تحديث مهم: توثيق الحساب',
      message: 'يتطلب هذا الحساب تأكيد ملكية البريد الإلكتروني قبل المتابعة.',
      canSendEmailVerification: true,
    );
  }

  Future<void> _sendEmailVerificationLink() async {
    if (_isSendingVerificationEmail) return;
    final initialUser = FirebaseAuth.instance.currentUser;
    if (initialUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('انتهت جلسة الدخول. سجّل الدخول ثم حاول مرة أخرى.'),
        ),
      );
      return;
    }
    if (initialUser.email?.trim().isNotEmpty != true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'لا يوجد بريد إلكتروني مرتبط بهذا الحساب لإرسال الرابط.',
          ),
        ),
      );
      return;
    }

    setState(() {
      _isSendingVerificationEmail = true;
      _verificationEmailSent = false;
      _refreshEmailVerificationScreen();
    });
    try {
      await initialUser.reload();
      final user = FirebaseAuth.instance.currentUser ?? initialUser;
      if (user.emailVerified) {
        await user.getIdToken(true);
        if (!mounted) return;
        setState(() {
          _isChecking = true;
          _nextScreen = null;
        });
        await _performAllChecks();
        return;
      }

      await FirebaseAuth.instance.setLanguageCode('ar');
      await user.sendEmailVerification(
        ActionCodeSettings(
          url: 'https://ashur-official.web.app/verified.html',
          handleCodeInApp: false,
        ),
      );

      if (!mounted) return;
      setState(() {
        _verificationEmailSent = true;
        _refreshEmailVerificationScreen();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'أُرسل رابط التوثيق إلى ${user.email ?? 'بريدك الإلكتروني'}. '
            'افتحه ثم ارجع واضغط «إعادة المحاولة».',
          ),
        ),
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      final message = switch (error.code) {
        'too-many-requests' =>
          'أُرسلت طلبات كثيرة. انتظر دقيقة ثم حاول مرة أخرى.',
        'network-request-failed' =>
          'تعذر الاتصال بخدمة التوثيق. تحقق من الإنترنت ثم حاول مرة أخرى.',
        'invalid-continue-uri' || 'unauthorized-continue-uri' =>
          'تعذر فتح صفحة العودة بعد التوثيق. حاول لاحقاً أو تواصل مع الدعم.',
        'user-disabled' => 'هذا الحساب معطل. تواصل مع مسؤول النظام.',
        _ => 'تعذر إرسال رابط التوثيق حالياً. حاول مرة أخرى بعد قليل.',
      };
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
    } on Exception catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تعذر إرسال رابط التوثيق. حاول مرة أخرى.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSendingVerificationEmail = false;
          _refreshEmailVerificationScreen();
        });
      } else {
        _isSendingVerificationEmail = false;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // إذا انتهت عمليات التحقق، نعرض الشاشة التالية
    if (!_isChecking && _nextScreen != null) {
      return _nextScreen!;
    }

    // أثناء التحقق، نعرض شاشة التحميل
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: AssyrianTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Opacity(
                opacity: _fadeAnimation.value,
                child: Transform.scale(
                  scale: _scaleAnimation.value,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // الشعار الآشوري الكبير
                      Expanded(
                        child: Center(
                          child: AssyrianTheme.getSimpleLamassuForAuth(
                            isDarkBackground: true,
                          ),
                        ),
                      ),

                      // اسم التطبيق
                      Text(
                        'آشور',
                        style: AssyrianTheme.titleStyle.copyWith(
                          fontSize: 48.sp,
                          color: AssyrianTheme.primaryGold,
                        ),
                      ),

                      SizedBox(height: 16.h),

                      // وصف التطبيق
                      Text(
                        'نظام إدارة متكامل',
                        style: AssyrianTheme.subtitleStyle.copyWith(
                          fontSize: 20.sp,
                          color: AssyrianTheme.ivoryWhite.withValues(
                            alpha: 0.8,
                          ),
                        ),
                      ),

                      SizedBox(height: 40.h),

                      // مؤشر التحميل
                      SizedBox(
                        width: 40.w,
                        height: 40.h,
                        child: LoadingWidget(size: 40),
                      ),

                      SizedBox(height: 16.h),

                      // نص حالة التحميل
                      Text(
                        _loadingText,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: AssyrianTheme.ivoryWhite.withValues(
                            alpha: 0.7,
                          ),
                          fontFamily: 'Cairo',
                        ),
                      ),

                      SizedBox(height: 60.h),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
