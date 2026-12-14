import 'package:crispai/features/auth/auth_screens.dart';
import 'package:crispai/l10n/generated/app_localizations.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

DioException _problem(int status, Map<String, Object?> body) {
  final request = RequestOptions(path: '/v1/auth/register');
  return DioException(
    requestOptions: request,
    response: Response<dynamic>(requestOptions: request, statusCode: status, data: body),
  );
}

DioException _fieldError(String field, String code) => _problem(422, {
  'code': 'validation_error',
  'errors': [
    {
      'loc': ['body', field],
      'code': code,
      'message': 'x',
    },
  ],
});

void main() {
  final t = lookupAppLocalizations(const Locale('he'));

  test('a breached password says to choose another one', () {
    expect(authErrorMessage(_fieldError('password', 'password_breached'), t), t.passwordBreached);
  });

  test('a short password says how long it must be', () {
    expect(authErrorMessage(_fieldError('password', 'string_too_short'), t), t.passwordTooShort);
  });

  test('a rejected email says the address looks wrong', () {
    expect(authErrorMessage(_fieldError('email', 'value_error'), t), t.invalidEmail);
  });

  test('a rejected display name says how long it may be', () {
    expect(
      authErrorMessage(_fieldError('display_name', 'string_too_long'), t),
      t.invalidDisplayName,
    );
  });

  test('problem codes win over field errors', () {
    expect(authErrorMessage(_problem(409, {'code': 'email_taken'}), t), t.emailTaken);
    expect(
      authErrorMessage(_problem(401, {'code': 'invalid_credentials'}), t),
      t.invalidCredentials,
    );
    expect(authErrorMessage(_problem(429, {'code': 'rate_limited'}), t), t.tooManyAttempts);
  });

  test('anything else falls back to the generic message', () {
    expect(authErrorMessage(StateError('offline'), t), t.errorGeneric);
    expect(authErrorMessage(_problem(500, {'code': 'internal_error'}), t), t.errorGeneric);
  });
}
