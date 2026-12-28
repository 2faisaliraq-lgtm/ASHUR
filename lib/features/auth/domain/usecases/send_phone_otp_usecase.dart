import 'package:dartz/dartz.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/utils/validators.dart';
import '../repositories/auth_repository.dart';

/// Use Case لإرسال رمز التحقق إلى رقم الهاتف
class SendPhoneOTPUseCase {
  SendPhoneOTPUseCase(this.repository);
  final AuthRepository repository;

  /// [isSignup] - true للتسجيل (يجب ألا يكون الحساب موجوداً)
  /// [isSignup] - false لنسيان كلمة المرور (يجب أن يكون الحساب موجوداً)
  Future<Either<Failure, String>> call(
    String phoneNumber, {
    bool isSignup = true,
    bool isPasswordReset = false,
  }) async {
    if (phoneNumber.isEmpty) {
      return const Left(AuthFailure('رقم الهاتف مطلوب'));
    }

    final normalizedPhone = normalizePhoneNumber(phoneNumber);
    if (!_isValidPhoneNumber(normalizedPhone)) {
      return const Left(AuthFailure('رقم الهاتف غير صحيح'));
    }

    // Firebase does not expose a safe phone lookup before OTP verification.
    // Check duplicates only during signup; for login, Firebase confirms whether
    // the verified number belongs to an existing account after the OTP.
    if (!isSignup) {
      return repository.sendPhoneOTP(
        normalizedPhone,
        isSignup: false,
        isPasswordReset: isPasswordReset,
      );
    }

    final result = await repository.checkIfAccountExists(
      phoneNumber: normalizedPhone,
    );
    return result.fold(
      (failure) =>
          const Left(AuthFailure('فشل في التحقق من وجود الحساب'))
              as Either<Failure, String>,
      (exists) {
        if (isSignup) {
          // في حالة التسجيل: يجب ألا يكون الحساب موجوداً
          if (exists) {
            return const Left(AuthFailure('رقم الهاتف مستخدم بالفعل'))
                as Either<Failure, String>;
          }
        } else {
          // في حالة نسيان كلمة المرور: يجب أن يكون الحساب موجوداً
          if (!exists) {
            return const Left(AuthFailure('الحساب غير موجود'))
                as Either<Failure, String>;
          }
        }
        return repository.sendPhoneOTP(normalizedPhone, isSignup: true);
      },
    );
  }

  bool _isValidPhoneNumber(String phoneNumber) =>
      RegExp(r'^\+[1-9][0-9]{7,14}$').hasMatch(phoneNumber);
}
