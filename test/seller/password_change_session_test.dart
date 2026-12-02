import 'package:book_store_app/app/data/repositories/auth_repository.dart';
import 'package:book_store_app/app/network/base_client.dart';
import 'package:book_store_app/shared_prefrences/app_prefrences.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Answers the change-password PUT with a canned response or error.
class _FakeClient extends BaseClient {
  _FakeClient({this.data, this.error});
  final Map<String, dynamic>? data;
  final int? error;
  Map<String, dynamic>? sent;

  @override
  Future<Response> put(String url, {dynamic data, Map<String, dynamic>? queryParameters, bool requiresAuth = true}) async {
    sent = data as Map<String, dynamic>?;
    final ro = RequestOptions(path: url);
    if (error != null) {
      throw DioException(requestOptions: ro, response: Response(requestOptions: ro, statusCode: error, data: {'message': 'Current password is incorrect'}), type: DioExceptionType.badResponse);
    }
    return Response(requestOptions: ro, statusCode: 200, data: this.data);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    FlutterSecureStorage.setMockInitialValues({});
  });

  test('a successful password change stores the new token pair so the session stays logged in', () async {
    await AppPreferences.setTokens(accessToken: 'old-access', refreshToken: 'old-refresh');
    final client = _FakeClient(data: {
      'success': true,
      'data': {
        'token': {'accessToken': 'new-access', 'refreshToken': 'new-refresh'},
      },
    });
    final ok = await AuthRepository(client: client).changePassword(token: 'old-access', currentPassword: 'old-pw', newPassword: 'NewPass#2026x');
    expect(ok, isTrue);
    expect(client.sent, {'currentPassword': 'old-pw', 'newPassword': 'NewPass#2026x'});
    expect(await AppPreferences.getAccessTokenAsync(), 'new-access');
    expect(await AppPreferences.getRefreshToken(), 'new-refresh');
  });

  test('a refused change (wrong current password) keeps the old tokens and reports failure', () async {
    await AppPreferences.setTokens(accessToken: 'old-access', refreshToken: 'old-refresh');
    final ok = await AuthRepository(client: _FakeClient(error: 401)).changePassword(token: 'old-access', currentPassword: 'wrong', newPassword: 'NewPass#2026x');
    expect(ok, isFalse);
    expect(await AppPreferences.getAccessTokenAsync(), 'old-access');
    expect(await AppPreferences.getRefreshToken(), 'old-refresh');
  });

  test('a success answer without a token pair still succeeds and leaves the tokens', () async {
    await AppPreferences.setTokens(accessToken: 'old-access', refreshToken: 'old-refresh');
    final ok = await AuthRepository(client: _FakeClient(data: {'success': true})).changePassword(token: 'x', currentPassword: 'a', newPassword: 'b');
    expect(ok, isTrue);
    expect(await AppPreferences.getAccessTokenAsync(), 'old-access');
  });
}
