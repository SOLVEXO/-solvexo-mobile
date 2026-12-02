import 'package:book_store_app/app/network/api_constaints.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('release without a define uses production', () {
    expect(ApiConstants.resolveBaseUrl(define: '', release: true), 'https://api.edudeen.com');
  });
  test('debug/profile without a define never falls back to production', () {
    final url = ApiConstants.resolveBaseUrl(define: '', release: false);
    expect(url, ApiConstants.localUrl);
    expect(url.contains('edudeen.com'), isFalse);
  });
  test('an explicit define wins in every mode', () {
    expect(ApiConstants.resolveBaseUrl(define: 'http://10.0.2.2:3009', release: false), 'http://10.0.2.2:3009');
    expect(ApiConstants.resolveBaseUrl(define: 'http://10.0.2.2:3009', release: true), 'http://10.0.2.2:3009');
  });
  test('this (test) build is not release and not pointed at production', () {
    expect(ApiConstants.isProduction, isFalse);
    expect(ApiConstants.usesLocalDefault, isTrue);
  });
}
